import asyncpg
from app.core.config import settings

class Database:
    pool = None

    @classmethod
    async def connect(cls):
        if cls.pool is None:
            # Note: ?sslmode=require might need to be passed separately or parsed for asyncpg,
            # but usually passing the standard DSN works.
            dsn = settings.DATABASE_URL
            cls.pool = await asyncpg.create_pool(dsn)
            
    @classmethod
    async def close(cls):
        if cls.pool is not None:
            await cls.pool.close()
            cls.pool = None

async def get_db_connection():
    async with Database.pool.acquire() as conn:
        yield conn
