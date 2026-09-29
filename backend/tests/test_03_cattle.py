"""Tests for Cattle Profile Management & Ear-Tag Identification."""
import uuid

def test_list_cattle(client, auth_headers):
    response = client.get("/api/v1/cattle/", headers=auth_headers)
    assert response.status_code == 200
    assert isinstance(response.json(), list)

def test_add_cattle_success(client, auth_headers):
    unique_tag = f"TAG-{uuid.uuid4().hex[:5].upper()}"
    payload = {
        "tag_id": unique_tag,
        "name": "Kamadhenu",
        "breed": "Sahiwal",
        "gender": "female",
        "farm_id": 1,
        "status": "active",
        "location_or_shed": "Shed B",
        "notes": "Healthy dairy cow",
    }
    response = client.post("/api/v1/cattle/", headers=auth_headers, json=payload)
    assert response.status_code == 201
    data = response.json()
    assert data["tag_id"] == unique_tag
    assert data["name"] == "Kamadhenu"
    assert data["breed"] == "Sahiwal"

def test_get_cattle_by_tag_id(client, auth_headers, test_cattle_id):
    # Fetch test cow tag
    cow = client.get(f"/api/v1/cattle/{test_cattle_id}", headers=auth_headers).json()
    tag = cow["tag_id"]

    response = client.get(f"/api/v1/cattle/tag/{tag}", headers=auth_headers)
    assert response.status_code == 200
    assert response.json()["id"] == test_cattle_id
    assert response.json()["tag_id"] == tag

def test_get_cattle_by_id(client, auth_headers, test_cattle_id):
    response = client.get(f"/api/v1/cattle/{test_cattle_id}", headers=auth_headers)
    assert response.status_code == 200
    assert response.json()["id"] == test_cattle_id

def test_duplicate_tag_rejected(client, auth_headers):
    payload = {
        "tag_id": "TEST-COW-999",
        "name": "Duplicate Cow",
        "breed": "Jersey",
        "gender": "female",
        "farm_id": 1,
        "status": "active",
    }
    response = client.post("/api/v1/cattle/", headers=auth_headers, json=payload)
    assert response.status_code == 400
    assert "already exists" in response.json()["detail"]

def test_search_cattle(client, auth_headers):
    response = client.get("/api/v1/cattle/?search=TEST-COW", headers=auth_headers)
    assert response.status_code == 200
    items = response.json()
    assert len(items) >= 1
    assert any("TEST-COW" in c["tag_id"] for c in items)
