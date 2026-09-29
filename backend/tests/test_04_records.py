"""Tests for Health, Vaccination, and Breeding Records."""
from datetime import date, timedelta

def test_add_and_list_health_record(client, auth_headers, test_cattle_id):
    today_str = date.today().isoformat()
    payload = {
        "cattle_id": test_cattle_id,
        "record_date": today_str,
        "diagnosis": "Mild Fever",
        "symptoms": "High temperature, reduced appetite",
        "treatment": "Paracetamol bolus administered",
        "vet_name": "Dr. Sharma",
        "status": "under_treatment",
    }
    response = client.post("/api/v1/health-records/", headers=auth_headers, json=payload)
    assert response.status_code == 201
    record = response.json()
    assert record["diagnosis"] == "Mild Fever"
    assert record["cattle_id"] == test_cattle_id

    # Retrieve health history
    list_res = client.get(f"/api/v1/health-records/cattle/{test_cattle_id}", headers=auth_headers)
    assert list_res.status_code == 200
    records = list_res.json()
    assert len(records) >= 1
    assert any(r["diagnosis"] == "Mild Fever" for r in records)

def test_add_and_list_vaccination(client, auth_headers, test_cattle_id):
    today = date.today()
    next_due = today + timedelta(days=180)
    payload = {
        "cattle_id": test_cattle_id,
        "vaccine_name": "FMD (Foot and Mouth Disease)",
        "administered_date": today.isoformat(),
        "next_due_date": next_due.isoformat(),
        "batch_number": "FMD-TEST-001",
        "administered_by": "Dr. Sharma",
    }
    response = client.post("/api/v1/vaccinations/", headers=auth_headers, json=payload)
    assert response.status_code == 201
    data = response.json()
    assert data["vaccine_name"] == "FMD (Foot and Mouth Disease)"
    assert data["next_due_date"] == next_due.isoformat()

    # List vaccinations for cow
    list_res = client.get(f"/api/v1/vaccinations/cattle/{test_cattle_id}", headers=auth_headers)
    assert list_res.status_code == 200
    assert len(list_res.json()) >= 1

def test_breeding_gestation_calculation(client, auth_headers, test_cattle_id):
    insemination = date.today()
    expected_calving = insemination + timedelta(days=283)

    payload = {
        "cattle_id": test_cattle_id,
        "insemination_date": insemination.isoformat(),
        "breeding_type": "artificial_insemination",
        "sire_details": "Gir Bull Straw #B-204",
        "is_pregnant": True,
    }
    response = client.post("/api/v1/breeding/", headers=auth_headers, json=payload)
    assert response.status_code == 201
    data = response.json()
    assert data["expected_calving_date"] == expected_calving.isoformat(), (
        f"Expected auto-calving date {expected_calving.isoformat()}, got {data['expected_calving_date']}"
    )
