from pydantic_settings import BaseSettings, SettingsConfigDict

class Settings(BaseSettings):
    DATABASE_URL: str
    GOOGLE_MAPS_API_KEY: str = ""
    SECRET_KEY: str = "super_secret_temporary_key_replace_me_in_production"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 7 # 7 days
    LOGESTECHS_WEBHOOK_SECRET: str = "super_secret_webhook_key"
    
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

settings = Settings()
