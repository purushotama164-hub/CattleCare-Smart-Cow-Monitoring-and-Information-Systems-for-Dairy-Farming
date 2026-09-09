"""
Application entrypoint.

Phase 2 scope: app boots, connects to PostgreSQL, exposes a health check.
Real feature routers (auth, owners, cows, ...) get mounted here starting
Phase 3 — deliberately not present yet so this stays testable in isolation.
"""
from fastapi import FastAPI
from sqlalchemy import text

from app.core.config import get_settings
from app.core.database import engine

settings = get_settings()

app = FastAPI(
    title=settings.APP_NAME,
    version="0.1.0",
    description="AI-Driven Cattle Health and Farm Monitoring System — REST API",
)


@app.get("/", tags=["system"])
def root():
    return {"service": settings.APP_NAME, "environment": settings.ENVIRONMENT, "status": "running"}


@app.get("/health", tags=["system"])
def health_check():
    """
    Confirms the API process is up AND can reach the database — the two
    things most likely to silently break in deployment.
    """
    db_status = "unknown"
    try:
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        db_status = "connected"
    except Exception as exc:  # noqa: BLE001 — intentionally broad for a health probe
        db_status = f"error: {exc}"

    return {
        "api": "ok",
        "database": db_status,
    }
