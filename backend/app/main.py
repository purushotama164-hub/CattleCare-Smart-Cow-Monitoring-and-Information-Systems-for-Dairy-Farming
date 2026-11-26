from app.core.bootstrap import run_schema_and_seed_bootstrap
from app.core.config import settings
from app.database import get_db
from app.routers import (
    auth,
    breeding,
    cattle,
    dashboard,
    farms,
    health,
    insurance,
    ml_risk,
)
from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text
from sqlalchemy.orm import Session

try:
    run_schema_and_seed_bootstrap()
except Exception:
    pass

app = FastAPI(
    title=settings.PROJECT_NAME,
    description="Smart Cow Monitoring and Information System for Dairy Farming",
    version=settings.PROJECT_VERSION,
)

# Enable CORS for Web Browsers, Emulators, and Mobile Devices
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Register API Routers
app.include_router(auth.router, prefix="/api/v1")
app.include_router(dashboard.router, prefix="/api/v1")
app.include_router(farms.router, prefix="/api/v1")
app.include_router(cattle.router, prefix="/api/v1")
app.include_router(health.router, prefix="/api/v1")
app.include_router(breeding.router, prefix="/api/v1")
app.include_router(insurance.router, prefix="/api/v1")
app.include_router(ml_risk.router, prefix="/api/v1")

# Mount uploads directory for cow reference photos and identification documents
import os
from fastapi.staticfiles import StaticFiles
_uploads_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "uploads"))
os.makedirs(os.path.join(_uploads_dir, "cattle"), exist_ok=True)
app.mount("/uploads", StaticFiles(directory=_uploads_dir), name="uploads")


@app.get("/")
def read_root():
    return {
        "message": "Welcome to CattleCare API",
        "status": "Online",
        "project": "CattleCare: Smart Cow Monitoring and Information System",
    }


@app.get("/health")
def health_check():
    return {"status": "healthy"}


@app.get("/health/db")
def database_health_check(db: Session = Depends(get_db)):
    try:
        result = db.execute(text("SELECT 1")).scalar()
        return {
            "status": "healthy",
            "database": "connected",
            "database_name": settings.DB_NAME,
            "test_query_result": result,
        }
    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Database connection failed: {str(e)}"
        )