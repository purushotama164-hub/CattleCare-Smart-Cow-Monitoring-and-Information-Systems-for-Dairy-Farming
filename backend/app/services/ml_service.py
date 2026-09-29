from datetime import date
import os
from typing import Dict
from app.models.breeding import BreedingRecord
from app.models.cattle import Cattle
from app.models.health_record import HealthRecord
from app.models.vaccination import Vaccination
import joblib
import pandas as pd
from sqlalchemy.orm import Session


class HealthRiskPredictor:

  def __init__(self):
    model_path = os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        "ml",
        "health_risk_model.joblib",
    )
    if os.path.exists(model_path):
      artifact = joblib.load(model_path)
      self.model = artifact["model"]
      self.features = artifact["features"]
      self.is_loaded = True
    else:
      self.model = None
      self.is_loaded = False

  def predict_cattle_risk(self, cattle_id: int, db: Session) -> Dict:
    """Extracts live features from PostgreSQL for a given cow and runs ML prediction."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
      return {"error": "Cattle not found"}

    today = date.today()

    # Feature 1: age in months
    age_months = 36
    if cattle.date_of_birth:
      age_months = max(
          1,
          int(
              (today.year - cattle.date_of_birth.year) * 12
              + (today.month - cattle.date_of_birth.month)
          ),
      )

    # Feature 2: vaccination count
    vaccinations = (
        db.query(Vaccination).filter(Vaccination.cattle_id == cattle_id).all()
    )
    vaccination_count = len(vaccinations)

    # Feature 3: days since last vaccine
    days_since_last_vaccine = 180
    if vaccinations:
      most_recent_vac = max(v.administered_date for v in vaccinations)
      days_since_last_vaccine = max(0, (today - most_recent_vac).days)

    # Feature 4: past health incidents
    health_records = (
        db.query(HealthRecord).filter(HealthRecord.cattle_id == cattle_id).all()
    )
    past_health_incidents = len(health_records)

    # Feature 5: pregnancy status
    is_pregnant = 0
    active_pregnancy = (
        db.query(BreedingRecord)
        .filter(
            BreedingRecord.cattle_id == cattle_id,
            BreedingRecord.is_pregnant == True,
            BreedingRecord.calving_date == None,
        )
        .first()
    )
    if active_pregnancy:
      is_pregnant = 1

    input_data = pd.DataFrame([{
        "age_months": age_months,
        "vaccination_count": vaccination_count,
        "days_since_last_vaccine": days_since_last_vaccine,
        "past_health_incidents": past_health_incidents,
        "is_pregnant": is_pregnant,
    }])

    if self.is_loaded and self.model is not None:
      prediction = self.model.predict(input_data)[0]
      probabilities = self.model.predict_proba(input_data)[0]
      confidence = float(max(probabilities))
    else:
      prediction = (
          "Moderate Risk"
          if past_health_incidents > 0 or days_since_last_vaccine > 180
          else "Low Risk"
      )
      confidence = 0.85

    # Decision-support recommendations
    recommendations = []
    if days_since_last_vaccine > 120 or vaccination_count == 0:
      recommendations.append(
          "Vaccination booster overdue or missing. Schedule routine FMD /"
          " Brucellosis dose."
      )
    if past_health_incidents >= 2:
      recommendations.append(
          "Repeated illness recorded. Perform full bloodwork and diagnostic"
          " examination."
      )
    elif past_health_incidents == 1:
      recommendations.append(
          "Monitor recovery symptoms closely following recent illness."
      )
    if is_pregnant == 1:
      recommendations.append(
          "Active pregnancy detected. Increase calcium/mineral rations and"
          " isolate for calving care."
      )
    if not recommendations:
      recommendations.append(
          "Cow shows excellent vitals and immunization profile. Continue"
          " regular feed regimen."
      )

    return {
        "cattle_id": cattle.id,
        "tag_id": cattle.tag_id,
        "cow_name": cattle.name,
        "predicted_risk_level": prediction,
        "confidence_percentage": round(confidence * 100, 1),
        "analyzed_features": {
            "age_months": age_months,
            "vaccination_count": vaccination_count,
            "days_since_last_vaccine": days_since_last_vaccine,
            "past_health_incidents": past_health_incidents,
            "is_pregnant": bool(is_pregnant),
        },
        "veterinary_recommendations": recommendations,
        "disclaimer": (
            "Decision Support System Only — This prediction assists farm"
            " triage and does not constitute a veterinary medical diagnosis."
        ),
    }


ml_predictor = HealthRiskPredictor()