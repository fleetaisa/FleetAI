import asyncio
import asyncpg
from app.core.config import settings

async def main():
    conn = await asyncpg.connect(settings.DATABASE_URL)
    users = await conn.fetch("SELECT id, email, full_name, role FROM users")
    print("USERS:")
    for u in users:
        print(dict(u))
        
    drivers = await conn.fetch("SELECT id, user_id, shift_status FROM drivers")
    print("\nDRIVERS:")
    for d in drivers:
        print(dict(d))
        
    await conn.close()

if __name__ == "__main__":
    asyncio.run(main())
