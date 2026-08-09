import asyncpg
from app.schemas.user import UserCreate
from app.core.security import get_password_hash, verify_password

async def create_user(db: asyncpg.Connection, user_in: UserCreate):
    hashed_password = get_password_hash(user_in.password)
    try:
        async with db.transaction():
            row = await db.fetchrow(
                """
                INSERT INTO users (email, password_hash, full_name, phone_number, role)
                VALUES ($1, $2, $3, $4, $5)
                RETURNING id, email, full_name, phone_number, role, is_active, created_at, updated_at
                """,
                user_in.email,
                hashed_password,
                user_in.full_name,
                user_in.phone_number,
                user_in.role.value
            )
            
            if row and user_in.role.value == 'driver':
                # Auto-assign this new user as a driver with default off_duty status
                await db.execute(
                    "INSERT INTO drivers (user_id, shift_status) VALUES ($1, 'off_duty')",
                    row['id']
                )
                
            return dict(row) if row else None
    except asyncpg.UniqueViolationError:
        return None

async def authenticate_user(db: asyncpg.Connection, email: str, password: str):
    row = await db.fetchrow(
        "SELECT id, email, password_hash, role, is_active FROM users WHERE email = $1",
        email
    )
    if not row:
        return None
    user = dict(row)
    if not verify_password(password, user["password_hash"]):
        return None
    return user
