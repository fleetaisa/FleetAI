import asyncio
import asyncpg
import bcrypt
import os

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://user:password@host:port/db")

async def main():
    conn = await asyncpg.connect(DATABASE_URL)
    
    target_email = "wajjiali@gmail.com"
    plain_password = "wajji123"
    
    # Check if user exists
    user = await conn.fetchrow('SELECT id FROM users WHERE email = $1', target_email)
    
    if user:
        # Hash new password
        salt = bcrypt.gensalt()
        hashed_password = bcrypt.hashpw(plain_password.encode('utf-8'), salt).decode('utf-8')
        
        # Update DB
        await conn.execute("UPDATE users SET password_hash = $1 WHERE email = $2", hashed_password, target_email)
        print(f"SUCCESS: Password for {target_email} has been reset to '{plain_password}'")
    else:
        print(f"ERROR: User with email {target_email} NOT FOUND in the database.")
        
    await conn.close()

if __name__ == "__main__":
    asyncio.run(main())
