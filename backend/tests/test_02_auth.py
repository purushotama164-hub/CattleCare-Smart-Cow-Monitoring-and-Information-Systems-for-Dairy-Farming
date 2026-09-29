"""Tests for Authentication & Authorization (JWT Tokens & Role-Based Access)."""
import uuid

def test_user_registration(client):
    unique_email = f"farmer_{uuid.uuid4().hex[:6]}@cattlecare.com"
    payload = {
        "email": unique_email,
        "password": "SecurePassword123",
        "full_name": "Kishan Kumar",
        "phone_number": "9123456780",
        "role": "farmer",
    }
    response = client.post("/api/v1/auth/register", json=payload)
    assert response.status_code == 201
    data = response.json()
    assert data["email"] == unique_email
    assert data["full_name"] == "Kishan Kumar"
    assert "hashed_password" not in data

def test_duplicate_registration_rejected(client):
    unique_email = f"dup_{uuid.uuid4().hex[:6]}@cattlecare.com"
    payload = {
        "email": unique_email,
        "password": "Password123",
        "full_name": "Original User",
        "role": "farmer",
    }
    res1 = client.post("/api/v1/auth/register", json=payload)
    assert res1.status_code == 201

    # Attempt duplicate registration with the same email
    res2 = client.post("/api/v1/auth/register", json=payload)
    assert res2.status_code == 400
    assert "already registered" in res2.json()["detail"]

def test_login_success(client):
    response = client.post(
        "/api/v1/auth/login/json",
        json={"email": "test_farmer@cattlecare.com", "password": "FarmerTest123"},
    )
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert data["token_type"] == "bearer"
    assert data["user"]["email"] == "test_farmer@cattlecare.com"

def test_login_invalid_password(client):
    response = client.post(
        "/api/v1/auth/login/json",
        json={"email": "test_farmer@cattlecare.com", "password": "WrongPassword999"},
    )
    assert response.status_code == 401
    assert "Incorrect email or password" in response.json()["detail"]

def test_get_current_user_profile(client, auth_headers):
    response = client.get("/api/v1/auth/me", headers=auth_headers)
    assert response.status_code == 200
    data = response.json()
    assert data["email"] == "test_farmer@cattlecare.com"
    assert data["full_name"] == "Test Farmer Ramesh"

def test_unauthorized_access_rejected(client):
    response = client.get("/api/v1/auth/me")
    assert response.status_code == 401
