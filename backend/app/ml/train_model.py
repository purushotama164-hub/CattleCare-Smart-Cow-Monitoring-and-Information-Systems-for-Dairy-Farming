import os
import joblib
import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import classification_report
from sklearn.model_selection import train_test_split

np.random.seed(42)


def generate_synthetic_dairy_data(n_samples: int = 600) -> pd.DataFrame:
  """Generates a realistic clinical dairy dataset based on veterinary guidelines:

  - age_months: Age of cow (6 to 140 months)
  - vaccination_count: Number of completed vaccines (0 to 8)
  - days_since_last_vaccine: Recency of immunization (15 to 400 days)
  - past_health_incidents: Number of prior disease treatments (0 to 6)
  - is_pregnant: 1 if pregnant (higher metabolic stress), 0 otherwise
  """
  age = np.random.randint(6, 130, size=n_samples)
  vaccination_count = np.random.randint(0, 8, size=n_samples)
  days_since_vac = np.random.randint(15, 400, size=n_samples)
  past_incidents = np.random.randint(0, 6, size=n_samples)
  is_pregnant = np.random.choice([0, 1], size=n_samples, p=[0.6, 0.4])

  # Calculate veterinary vulnerability score
  risk_score = (
      (past_incidents * 2.2)
      + (days_since_vac / 80.0)
      + (is_pregnant * 1.5)
      - (vaccination_count * 1.8)
      + (np.where(age > 96, 2.0, 0.0))  # Older cows have higher vulnerability
  )

  # Categorical labels
  labels = []
  for score in risk_score:
    if score >= 4.5:
      labels.append("High Risk")
    elif score >= 1.5:
      labels.append("Moderate Risk")
    else:
      labels.append("Low Risk")

  return pd.DataFrame({
      "age_months": age,
      "vaccination_count": vaccination_count,
      "days_since_last_vaccine": days_since_vac,
      "past_health_incidents": past_incidents,
      "is_pregnant": is_pregnant,
      "risk_level": labels,
  })


def train_and_save_model():
  print("=" * 50)
  print("   CATTLECARE HEALTH-RISK ML MODEL TRAINING")
  print("=" * 50)

  df = generate_synthetic_dairy_data(n_samples=600)
  features = [
      "age_months",
      "vaccination_count",
      "days_since_last_vaccine",
      "past_health_incidents",
      "is_pregnant",
  ]
  X = df[features]
  y = df["risk_level"]

  print(f"Dataset shape: {df.shape}")
  print(f"Training features: {features}")
  print(f"Target classes: {sorted(list(y.unique()))}")

  # 80% train, 20% validation
  X_train, X_test, y_train, y_test = train_test_split(
      X, y, test_size=0.2, random_state=42, stratify=y
  )

  # Train Random Forest Classifier
  model = RandomForestClassifier(
      n_estimators=100, max_depth=6, random_state=42
  )
  model.fit(X_train, y_train)

  accuracy = model.score(X_test, y_test)
  print(f"\nModel Accuracy: {accuracy * 100:.2f}%")
  print("\nClassification Report:")
  y_pred = model.predict(X_test)
  print(classification_report(y_test, y_pred))

  # Save trained artifact
  output_dir = os.path.dirname(os.path.abspath(__file__))
  model_path = os.path.join(output_dir, "health_risk_model.joblib")

  artifact = {
      "model": model,
      "features": features,
      "accuracy": accuracy,
      "classes": model.classes_.tolist(),
  }
  joblib.dump(artifact, model_path)
  print(f"Model successfully saved to: {model_path}")
  print("Training complete!\n" + "=" * 50)


if __name__ == "__main__":
  train_and_save_model()