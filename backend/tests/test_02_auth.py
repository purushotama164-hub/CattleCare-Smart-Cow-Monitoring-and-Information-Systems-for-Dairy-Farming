"""Tests for Authentication & Authorization (JWT Tokens, 5 Unique ID Roles & Role-Based Registration)."""
import uuid


def test_staff_user_registration_with_unique_id(client):
    unique_email = f"field_{uuid.uuid4().hex[:6]}@cattlecare.com"
    payload = {
        "email": unique_email,
        "password": "SecurePassword123",
        "full_name": "Kishan Field Vet",
        "phone_number": "9123456780",
        "role": "field_worker",
    }
    response = client.post("/api/v1/auth/register", json=payload)
    assert response.status_code == 201
    data = response.json()
    assert data["email"] == unique_email
    assert data["full_name"] == "Kishan Field Vet"
    assert data["role"] == "field_worker"
    assert data["unique_id"].startswith("FLD-")
    assert "hashed_password" not in data


def test_public_farmer_registration_rejected(client):
    """Farmers can ONLY be registered by Dairy People."""
    unique_email = f"farmer_{uuid.uuid4().hex[:6]}@cattlecare.com"
    payload = {
        "email": unique_email,
        "password": "SecurePassword123",
        "full_name": "Unauthorized Farmer",
        "role": "farmer",
    }
    response = client.post("/api/v1/auth/register", json=payload)
    assert response.status_code == 403
    assert "Dairy People" in response.json()["detail"]



def test_dairy_person_registers_farmer(client, dairy_headers):
    """Dairy Person (DRY-001) can register a Farmer and generate a FRM-XXX Unique ID."""
    unique_email = f"dairy_farmer_{uuid.uuid4().hex[:6]}@cattlecare.com"
    payload = {
        "email": unique_email,
        "password": "FarmerPassword123",
        "full_name": "Gopal Dairy Farmer",
        "phone_number": "9888777666",
        "role": "farmer",
    }
    response = client.post(
        "/api/v1/auth/register-farmer",
        headers=dairy_headers,
        json=payload,
    )
    assert response.status_code == 201
    data = response.json()
    assert data["email"] == unique_email
    assert data["role"] == "farmer"
    assert data["unique_id"].startswith("FRM-")


def test_duplicate_registration_rejected(client):
    unique_email = f"dup_{uuid.uuid4().hex[:6]}@cattlecare.com"
    payload = {
        "email": unique_email,
        "password": "Password123",
        "full_name": "Original Staff User",
        "role": "veterinarian",
    }
    res1 = client.post("/api/v1/auth/register", json=payload)
    assert res1.status_code == 201

    # Attempt duplicate registration with the same email
    res2 = client.post("/api/v1/auth/register", json=payload)
    assert res2.status_code == 400
    assert "already registered" in res2.json()["detail"]


def test_login_by_email_and_unique_id(client):
    # Login via email
    response = client.post(
        "/api/v1/auth/login/json",
        json={"email": "test_farmer@cattlecare.com", "password": "FarmerTest123"},
    )
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert data["token_type"] == "bearer"
    assert data["user"]["email"] == "test_farmer@cattlecare.com"

    # Login via Unique ID across all 5 roles
    for uid in ["VET-001", "FLD-001", "FRM-001", "INS-001", "DRY-001"]:
        uid_res = client.post(
            "/api/v1/auth/login/json",
            json={"email": uid, "password": "password123"},
        )
        assert uid_res.status_code == 200, f"Login failed for Unique ID {uid}"
        assert uid_res.json()["user"]["unique_id"] == uid


def test_login_invalid_password(client):
    response = client.post(
        "/api/v1/auth/login/json",
        json={"email": "test_farmer@cattlecare.com", "password": "WrongPassword999"},
    )
    assert response.status_code == 401
    assert "Incorrect" in response.json()["detail"]


def test_get_current_user_profile(client, auth_headers):
    response = client.get("/api/v1/auth/me", headers=auth_headers)
    assert response.status_code == 200
    data = response.json()
    assert data["email"] == "test_farmer@cattlecare.com"
    assert data["full_name"] == "Test Farmer Ramesh"
    assert data["unique_id"] is not None


def test_unauthorized_access_rejected(client):
    response = client.get("/api/v1/auth/me")
    assert response.status_code == 401


def test_dairy_views_registered_users_directory_and_stats(
    client, dairy_headers, auth_headers
):
    """Dairy People can view all registered users and breakdown stats; Farmers are forbidden."""
    # Forbidden for Farmer
    forbidden_res = client.get("/api/v1/auth/users", headers=auth_headers)
    assert forbidden_res.status_code == 403

    # Permitted for Dairy Person
    response = client.get("/api/v1/auth/users", headers=dairy_headers)
    assert response.status_code == 200
    data = response.json()
    assert "stats" in data
    assert "users" in data
    stats = data["stats"]
    assert stats["total_users"] >= 5
    assert stats["farmers_count"] >= 1
    assert stats["dairy_people_count"] >= 1
    assert isinstance(data["users"], list)
    assert any(u["role"] == "farmer" for u in data["users"])


def test_dairy_updates_farmer_details(
    client, dairy_headers, auth_headers, test_farmer
):
    """Dairy People can update a Farmer's contact and farm information."""
    # Farmer cannot update another farmer via dairy endpoint
    forbidden_res = client.put(
        f"/api/v1/auth/farmers/{test_farmer.id}",
        headers=auth_headers,
        json={"full_name": "Unauthorized Change"},
    )
    assert forbidden_res.status_code == 403

    # Dairy person updates the farmer
    update_payload = {
        "full_name": "Test Farmer Ramesh Updated",
        "phone_number": "9876543219",
        "farm_name": "Ramesh Green Meadows Dairy Farm",
        "farm_location": "Cooperative Sector B-4",
        "is_active": True,
    }
    response = client.put(
        f"/api/v1/auth/farmers/{test_farmer.id}",
        headers=dairy_headers,
        json=update_payload,
    )
    assert response.status_code == 200
    updated = response.json()
    assert updated["id"] == test_farmer.id
    assert updated["full_name"] == "Test Farmer Ramesh Updated"
    assert updated["phone_number"] == "9876543219"
    assert updated["farm_name"] == "Ramesh Green Meadows Dairy Farm"
    assert updated["farm_location"] == "Cooperative Sector B-4"

