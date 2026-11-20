"""Tests for Health, Vaccination, Breeding Repeat Insemination, 70-85d Pregnancy Check & Insurance Amount Update."""
import uuid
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


def test_breeding_repeat_insemination_drops_older_expected_date_and_75d_alert(
    client, field_worker_headers, auth_headers
):
    """
    1. When a cow is re-inseminated before calving, drop the older expected_calving_date
       WITHOUT deleting the older insemination_date.
    2. When an insemination is between 70 and 85 days old, generate a pregnancy_check reminder.
    """
    tag = f"BREED-{uuid.uuid4().hex[:5].upper()}"
    cow_res = client.post(
        "/api/v1/cattle/",
        headers=field_worker_headers,
        json={
            "tag_id": tag,
            "name": "Ganga Breeding Cow",
            "breed": "Gir",
            "gender": "female",
            "farm_id": 1,
            "status": "active",
        },
    )
    assert cow_res.status_code == 201
    cow_id = cow_res.json()["id"]

    # First insemination (100 days ago)
    first_insem = date.today() - timedelta(days=100)
    res1 = client.post(
        "/api/v1/breeding/",
        headers=field_worker_headers,
        json={
            "cattle_id": cow_id,
            "insemination_date": first_insem.isoformat(),
            "breeding_type": "artificial_insemination",
            "sire_details": "Straw #101",
            "is_pregnant": False,
        },
    )
    assert res1.status_code == 201
    rec1_id = res1.json()["id"]
    assert res1.json()["expected_calving_date"] == (first_insem + timedelta(days=283)).isoformat()

    # Second (repeat) insemination 75 days ago (within 70-85 day pregnancy check window)
    second_insem = date.today() - timedelta(days=75)
    res2 = client.post(
        "/api/v1/breeding/",
        headers=field_worker_headers,
        json={
            "cattle_id": cow_id,
            "insemination_date": second_insem.isoformat(),
            "breeding_type": "artificial_insemination",
            "sire_details": "Straw #202",
            "is_pregnant": False,
        },
    )
    assert res2.status_code == 201
    assert res2.json()["expected_calving_date"] == (second_insem + timedelta(days=283)).isoformat()

    # Check breeding history: older record must preserve insemination_date but drop expected_calving_date
    history = client.get(f"/api/v1/breeding/cattle/{cow_id}", headers=auth_headers).json()
    older_rec = next(r for r in history if r["id"] == rec1_id)
    assert older_rec["insemination_date"] == first_insem.isoformat()
    assert older_rec["expected_calving_date"] is None

    # Check dashboard summary for 70-85 day pregnancy confirmation reminder
    dash = client.get("/api/v1/dashboard/summary", headers=auth_headers).json()
    preg_alerts = [
        r for r in dash["reminders"]
        if r["reminder_type"] == "pregnancy_check" and r["tag_id"] == tag
    ]
    assert len(preg_alerts) >= 1


def test_insurance_person_creates_and_updates_insurance_amount(
    client, insurance_headers, test_cattle_id
):
    """Insurance People can create a policy and update the insurance amount for a cow."""
    pol_num = f"POL-{uuid.uuid4().hex[:6].upper()}"
    today = date.today()
    create_res = client.post(
        "/api/v1/insurance/",
        headers=insurance_headers,
        json={
            "cattle_id": test_cattle_id,
            "provider_name": "National Livestock Insurance",
            "policy_number": pol_num,
            "sum_insured": 60000.0,
            "premium_amount": 1800.0,
            "start_date": today.isoformat(),
            "expiry_date": (today + timedelta(days=365)).isoformat(),
            "is_active": True,
        },
    )
    assert create_res.status_code == 201
    policy_id = create_res.json()["id"]
    assert float(create_res.json()["sum_insured"]) == 60000.0

    # Insurance person updates coverage amount
    update_res = client.put(
        f"/api/v1/insurance/{policy_id}",
        headers=insurance_headers,
        json={
            "sum_insured": 85000.0,
            "premium_amount": 2200.0,
        },
    )
    assert update_res.status_code == 200
    assert float(update_res.json()["sum_insured"]) == 85000.0
    assert float(update_res.json()["premium_amount"]) == 2200.0

