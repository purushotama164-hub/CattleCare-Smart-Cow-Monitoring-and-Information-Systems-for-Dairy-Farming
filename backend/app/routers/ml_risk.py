from typing import Annotated
from app.core.deps import get_current_user
from app.database import get_db
from app.models.cattle import Cattle
from app.models.user import User
from app.services.ml_service import ml_predictor
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

router = APIRouter(prefix="/ml", tags=["AI/ML Health Decision Support"])


@router.get("/predict-risk/{cattle_id}")
def predict_cattle_health_risk(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Predicts health-risk vulnerability level (Low, Moderate, High) using scikit-learn.

    Clearly labeled as Decision Support and not veterinary diagnosis.
    """
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Cattle with ID {cattle_id} not found",
        )

    return ml_predictor.predict_cattle_risk(cattle_id=cattle_id, db=db)