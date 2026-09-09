"""
Application configuration.

All values are read from environment variables (via a .env file in development).
Never hard-code secrets, DB credentials, or API keys here — see .env.example
for the variables this app expects.
"""
from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    # --- App ---
    APP_NAME: str = "CattleCare API"
    ENVIRONMENT: str = "development"  # development | staging | production
    DEBUG: bool = True

    # --- Database ---
    # Example: postgresql+psycopg2://cattlecare_user:password@localhost:5432/cattlecare_db
    DATABASE_URL: str

    # --- Auth (used from Phase 3 onward, defined now so .env is stable) ---
    JWT_SECRET_KEY: str
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 12  # 12 hours

    # --- AI microservice (used from Phase 11 onward) ---
    AI_SERVICE_URL: str = "http://localhost:9000"

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=True,
        extra="ignore",
    )


@lru_cache
def get_settings() -> Settings:
    """
    Cached settings loader — .env is read once per process, not on every request.
    """
    return Settings()
