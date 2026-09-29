"""Tests for Scikit-Learn AI/ML Health-Risk Triage Decision Support."""

def test_ml_risk_prediction(client, auth_headers, test_cattle_id):
    response = client.get(f"/api/v1/ml/predict-risk/{test_cattle_id}", headers=auth_headers)
    assert response.status_code == 200
    data = response.json()

    assert data["cattle_id"] == test_cattle_id
    assert data["predicted_risk_level"] in ["Low Risk", "Moderate Risk", "High Risk"]
    assert 0.0 <= data["confidence_percentage"] <= 100.0

    features = data["analyzed_features"]
    assert "age_months" in features
    assert "vaccination_count" in features
    assert "days_since_last_vaccine" in features
    assert "past_health_incidents" in features
    assert "is_pregnant" in features

    recommendations = data["veterinary_recommendations"]
    assert isinstance(recommendations, list)
    assert len(recommendations) > 0

    # Ethical / Academic Requirement: Legal veterinary disclaimer must be present
    assert "disclaimer" in data
    assert "Decision Support" in data["disclaimer"]
    assert "not constitute a veterinary medical diagnosis" in data["disclaimer"]

def test_ml_risk_not_found(client, auth_headers):
    response = client.get("/api/v1/ml/predict-risk/999999", headers=auth_headers)
    assert response.status_code == 404
    assert "not found" in response.json()["detail"].lower()
