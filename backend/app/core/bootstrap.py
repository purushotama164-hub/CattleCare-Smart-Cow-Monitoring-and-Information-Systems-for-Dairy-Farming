from sqlalchemy import text
from app.database import Base, SessionLocal, engine
from app.models.user import User, UserRole
from app.models.farm import Farm
from app.core.security import hash_password
import app.models  # noqa: F401


ROLE_PREFIXES = {
    UserRole.VETERINARIAN: "VET",
    UserRole.FIELD_WORKER: "FLD",
    UserRole.FARMER: "FRM",
    UserRole.INSURANCE_AGENT: "INS",
    UserRole.DAIRY_PERSON: "DRY",
    UserRole.ADMIN: "ADM",
}


def generate_unique_id(db, role: UserRole) -> str:
    prefix = ROLE_PREFIXES.get(role, "USR")
    existing = (
        db.query(User.unique_id)
        .filter(User.unique_id.like(f"{prefix}-%"))
        .all()
    )
    max_num = 0
    for (uid,) in existing:
        if uid and "-" in uid:
            try:
                num = int(uid.split("-")[-1])
                if num > max_num:
                    max_num = num
            except ValueError:
                pass
    return f"{prefix}-{max_num + 1:03d}"


def run_schema_and_seed_bootstrap():
    """Idempotent non-destructive schema evolution and role account seeding."""
    with engine.connect() as conn:
        conn.execution_options(isolation_level="AUTOCOMMIT")
        for role_val in ["FIELD_WORKER", "INSURANCE_AGENT", "DAIRY_PERSON"]:
            conn.execute(
                text(f"ALTER TYPE userrole ADD VALUE IF NOT EXISTS '{role_val}'")
            )
        conn.execute(
            text("ALTER TABLE users ADD COLUMN IF NOT EXISTS unique_id VARCHAR(50) UNIQUE")
        )
        conn.execute(
            text("ALTER TABLE cattle ADD COLUMN IF NOT EXISTS valuation_amount NUMERIC(12, 2)")
        )
        conn.execute(
            text("ALTER TABLE cattle ADD COLUMN IF NOT EXISTS last_sale_price NUMERIC(12, 2)")
        )
        conn.execute(
            text("ALTER TABLE cattle ADD COLUMN IF NOT EXISTS last_sale_date DATE")
        )
        conn.execute(
            text("ALTER TABLE cattle ADD COLUMN IF NOT EXISTS buyer_name VARCHAR(120)")
        )
        conn.execute(
            text("ALTER TABLE cattle ADD COLUMN IF NOT EXISTS buyer_contact VARCHAR(50)")
        )
        conn.execute(
            text("ALTER TABLE cattle ADD COLUMN IF NOT EXISTS image_url TEXT")
        )

    Base.metadata.create_all(bind=engine)

    db = SessionLocal()
    try:
        # 1. Seed / Ensure default accounts for all 5 login roles
        default_accounts = [
            {
                "unique_id": "VET-001",
                "email": "vet@cattlecare.com",
                "full_name": "Dr. Arvind Sharma (Vet Doctor)",
                "phone_number": "9800000001",
                "role": UserRole.VETERINARIAN,
            },
            {
                "unique_id": "FLD-001",
                "email": "field@cattlecare.com",
                "full_name": "Suresh Verma (Field Vet Worker)",
                "phone_number": "9800000002",
                "role": UserRole.FIELD_WORKER,
            },
            {
                "unique_id": "FRM-001",
                "email": "farmer@cattlecare.com",
                "full_name": "Ramesh Patel (Dairy Farmer)",
                "phone_number": "9800000003",
                "role": UserRole.FARMER,
            },
            {
                "unique_id": "INS-001",
                "email": "insurance@cattlecare.com",
                "full_name": "Meera Nair (Insurance Officer)",
                "phone_number": "9800000004",
                "role": UserRole.INSURANCE_AGENT,
            },
            {
                "unique_id": "DRY-001",
                "email": "dairy@cattlecare.com",
                "full_name": "Kiran Desai (Dairy Cooperative)",
                "phone_number": "9800000005",
                "role": UserRole.DAIRY_PERSON,
            },
        ]

        for acc in default_accounts:
            user = db.query(User).filter(User.email == acc["email"]).first()
            if not user:
                # Check if unique_id is already taken by another record
                uid_collision = (
                    db.query(User)
                    .filter(User.unique_id == acc["unique_id"])
                    .first()
                )
                uid_to_use = (
                    acc["unique_id"]
                    if not uid_collision
                    else generate_unique_id(db, acc["role"])
                )
                user = User(
                    unique_id=uid_to_use,
                    email=acc["email"],
                    hashed_password=hash_password("password123"),
                    full_name=acc["full_name"],
                    phone_number=acc["phone_number"],
                    role=acc["role"],
                    is_active=True,
                )
                db.add(user)
                db.commit()
                db.refresh(user)
            else:
                if not user.unique_id:
                    user.unique_id = acc["unique_id"]
                user.role = acc["role"]
                user.hashed_password = hash_password("password123")
                user.is_active = True
                db.commit()


            if user.role == UserRole.FARMER:
                farm = db.query(Farm).filter(Farm.owner_id == user.id).first()
                if not farm:
                    db.add(
                        Farm(
                            name=f"{user.full_name}'s Farm",
                            owner_id=user.id,
                            location="Main Village Dairy Sector",
                            contact_number=user.phone_number,
                        )
                    )
                    db.commit()

        # 2. Backfill unique_id for any existing users without one
        users_without_uid = (
            db.query(User).filter(User.unique_id.is_(None)).order_by(User.id.asc()).all()
        )
        for u in users_without_uid:
            u.unique_id = generate_unique_id(db, u.role)
            db.commit()

    finally:
        db.close()


if __name__ == "__main__":
    run_schema_and_seed_bootstrap()
    print("Schema migration and role seeding completed successfully!")
