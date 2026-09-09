"""
Phase 2 tests: confirm the database layer actually works, not just that
the code imports cleanly.

Requires a running PostgreSQL reachable via DATABASE_URL in .env.
Run with: pytest tests/test_phase2_db.py -v
"""
import pytest
from sqlalchemy.exc import IntegrityError

from app.core.database import SessionLocal, engine
from app.models import Owner, Cow
from app.models.enums import CowGender


@pytest.fixture
def db():
    session = SessionLocal()
    yield session
    session.rollback()
    # Clean up anything this test created, in FK-safe order.
    session.execute(Cow.__table__.delete())
    session.execute(Owner.__table__.delete())
    session.commit()
    session.close()


def test_database_is_reachable():
    with engine.connect() as conn:
        assert conn is not None


def test_create_owner_and_cow(db):
    owner = Owner(name="Test Owner", mobile_number="9000000001")
    db.add(owner)
    db.commit()
    db.refresh(owner)

    cow = Cow(
        ear_tag_number="TEST-EARTAG-001",
        owner_id=owner.owner_id,
        gender=CowGender.FEMALE,
    )
    db.add(cow)
    db.commit()
    db.refresh(cow)

    assert cow.cow_id is not None
    assert cow.status.value == "ACTIVE"  # default applied


def test_duplicate_ear_tag_rejected(db):
    owner = Owner(name="Test Owner 2", mobile_number="9000000002")
    db.add(owner)
    db.commit()
    db.refresh(owner)

    cow1 = Cow(ear_tag_number="TEST-DUP-001", owner_id=owner.owner_id, gender=CowGender.FEMALE)
    db.add(cow1)
    db.commit()

    cow2 = Cow(ear_tag_number="TEST-DUP-001", owner_id=owner.owner_id, gender=CowGender.MALE)
    db.add(cow2)
    with pytest.raises(IntegrityError):
        db.commit()
    db.rollback()


def test_cow_requires_owner(db):
    """Cow with a non-existent owner_id must be rejected by the FK constraint."""
    cow = Cow(ear_tag_number="TEST-NOOWNER-001", owner_id=999999, gender=CowGender.FEMALE)
    db.add(cow)
    with pytest.raises(IntegrityError):
        db.commit()
    db.rollback()
