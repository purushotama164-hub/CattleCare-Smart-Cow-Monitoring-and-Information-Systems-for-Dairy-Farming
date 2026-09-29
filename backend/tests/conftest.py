import pytest
from fastapi.testclient import TestClient
from app.main import app
from app.database import SessionLocal
from app.models.user import User, UserRole
from app.models.cattle import Cattle, CattleGender, CattleStatus
from app.models.farm import Farm
from app.core.security import hash_password

@pytest.fixture(scope="session")
def client():
    """Provides a FastAPI test client configured against the application."""
    with TestClient(app) as test_client:
        yield test_client

@pytest.fixture(scope="session")
def db_session():
    """Provides a database session for test setup and verification."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@pytest.fixture(scope="session", autouse=True)
def test_farmer(db_session):
    """Ensures a dedicated test farmer account exists in the database with known password."""
    email = "test_farmer@cattlecare.com"
    user = db_session.query(User).filter(User.email == email).first()
    if not user:
        user = User(
            email=email,
            hashed_password=hash_password("FarmerTest123"),
            full_name="Test Farmer Ramesh",
            phone_number="9876543210",
            role=UserRole.FARMER,
            is_active=True,
        )
        db_session.add(user)
        db_session.commit()
        db_session.refresh(user)
    else:
        user.full_name = "Test Farmer Ramesh"
        user.hashed_password = hash_password("FarmerTest123")
        user.is_active = True
        db_session.commit()
        db_session.refresh(user)

    # Ensure farm exists
    farm = db_session.query(Farm).filter(Farm.owner_id == user.id).first()
    if not farm:
        farm = Farm(
            name="Ramesh Test Dairy Farm",
            owner_id=user.id,
            location="Shed 1",
            contact_number="9876543210",
        )
        db_session.add(farm)
        db_session.commit()
        db_session.refresh(farm)

    return user

@pytest.fixture(scope="session")
def farmer_token(client, test_farmer):
    """Logs in as the test farmer and returns a valid JWT access token."""
    response = client.post(
        "/api/v1/auth/login/json",
        json={"email": "test_farmer@cattlecare.com", "password": "FarmerTest123"},
    )
    assert response.status_code == 200, f"Farmer login failed: {response.text}"
    return response.json()["access_token"]

@pytest.fixture(scope="session")
def auth_headers(farmer_token):
    """Returns Bearer authorization headers for authenticated requests."""
    return {"Authorization": f"Bearer {farmer_token}"}

@pytest.fixture(scope="session")
def test_cattle_id(client, auth_headers, db_session, test_farmer):
    """Ensures at least one test cow exists and returns its database ID."""
    tag = "TEST-COW-999"
    cattle = db_session.query(Cattle).filter(Cattle.tag_id == tag).first()
    if not cattle:
        farm = db_session.query(Farm).filter(Farm.owner_id == test_farmer.id).first()
        res = client.post(
            "/api/v1/cattle/",
            headers=auth_headers,
            json={
                "tag_id": tag,
                "name": "Nandini",
                "breed": "Gir",
                "gender": "female",
                "farm_id": farm.id if farm else 1,
                "status": "active",
                "location_or_shed": "Shed A",
            },
        )
        assert res.status_code == 201, f"Failed to create test cattle: {res.text}"
        return res.json()["id"]
    return cattle.id
