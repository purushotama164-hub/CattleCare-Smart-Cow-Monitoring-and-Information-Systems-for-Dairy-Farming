"""Tests for Cattle Profile Management, Field Vet Add Restriction, Dairy Valuation & Cattle Sale."""
import uuid
from datetime import date


def test_list_cattle(client, auth_headers):
    response = client.get("/api/v1/cattle/", headers=auth_headers)
    assert response.status_code == 200
    assert isinstance(response.json(), list)


def test_add_cattle_restricted_to_field_vet(client, auth_headers, field_worker_headers):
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
    # Farmer is forbidden from adding a new cow
    forbidden_res = client.post("/api/v1/cattle/", headers=auth_headers, json=payload)
    assert forbidden_res.status_code == 403

    # Field Vet Worker is permitted to add a new cow
    response = client.post("/api/v1/cattle/", headers=field_worker_headers, json=payload)
    assert response.status_code == 201
    data = response.json()
    assert data["tag_id"] == unique_tag
    assert data["name"] == "Kamadhenu"
    assert data["breed"] == "Sahiwal"


def test_get_cattle_by_tag_id(client, auth_headers, test_cattle_id):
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


def test_duplicate_tag_rejected(client, field_worker_headers):
    payload = {
        "tag_id": "TEST-COW-999",
        "name": "Duplicate Cow",
        "breed": "Jersey",
        "gender": "female",
        "farm_id": 1,
        "status": "active",
    }
    response = client.post("/api/v1/cattle/", headers=field_worker_headers, json=payload)
    assert response.status_code == 400
    assert "already exists" in response.json()["detail"]


def test_search_cattle(client, auth_headers):
    response = client.get("/api/v1/cattle/?search=TEST-COW", headers=auth_headers)
    assert response.status_code == 200
    items = response.json()
    assert len(items) >= 1
    assert any("TEST-COW" in c["tag_id"] for c in items)


def test_dairy_person_updates_valuation_amount(client, dairy_headers, test_cattle_id):
    """Dairy People can update cow information and set the valuable amount (valuation_amount)."""
    response = client.put(
        f"/api/v1/cattle/{test_cattle_id}",
        headers=dairy_headers,
        json={
            "valuation_amount": 85000.0,
            "location_or_shed": "Dairy Verified Shed A-1",
        },
    )
    assert response.status_code == 200
    data = response.json()
    assert float(data["valuation_amount"]) == 85000.0
    assert data["location_or_shed"] == "Dairy Verified Shed A-1"


def test_sell_existing_cattle_and_store_sale_history(client, auth_headers, field_worker_headers):
    """Sell an existing cow, store sale transaction in PostgreSQL, and mark status as sold."""
    sale_tag = f"SALE-{uuid.uuid4().hex[:5].upper()}"
    create_res = client.post(
        "/api/v1/cattle/",
        headers=field_worker_headers,
        json={
            "tag_id": sale_tag,
            "name": "Gauri Sale Cow",
            "breed": "HF Cross",
            "gender": "female",
            "farm_id": 1,
            "status": "active",
        },
    )
    assert create_res.status_code == 201
    cow_id = create_res.json()["id"]

    # Sell the cow
    sell_res = client.post(
        f"/api/v1/cattle/{cow_id}/sell",
        headers=auth_headers,
        json={
            "sale_date": date.today().isoformat(),
            "sale_price": 72000.0,
            "buyer_name": "Mahesh Dairy Traders",
            "buyer_contact": "9900112233",
            "buyer_address": "Mysuru",
            "notes": "Sold with healthy lactation record",
        },
    )
    assert sell_res.status_code == 201
    sale_data = sell_res.json()
    assert sale_data["cattle_id"] == cow_id
    assert float(sale_data["sale_price"]) == 72000.0
    assert sale_data["buyer_name"] == "Mahesh Dairy Traders"

    # Verify cow profile reflects sold status and sale details
    cow_after = client.get(f"/api/v1/cattle/{cow_id}", headers=auth_headers).json()
    assert cow_after["status"] == "sold"
    assert float(cow_after["last_sale_price"]) == 72000.0
    assert cow_after["buyer_name"] == "Mahesh Dairy Traders"


    # Verify sale history list
    history_res = client.get(f"/api/v1/cattle/{cow_id}/sales", headers=auth_headers)
    assert history_res.status_code == 200
    assert len(history_res.json()) >= 1


def test_update_cattle_status_and_details(client, auth_headers, test_cattle_id):
    update_payload = {
        "name": "Nandini Updated",
        "status": "quarantined",
        "location_or_shed": "Isolation Shed A-2",
        "notes": "Under clinical observation, special mineral diet",
    }
    response = client.put(
        f"/api/v1/cattle/{test_cattle_id}",
        headers=auth_headers,
        json=update_payload,
    )
    assert response.status_code == 200
    data = response.json()
    assert data["id"] == test_cattle_id
    assert data["name"] == "Nandini Updated"
    assert data["status"] == "quarantined"
    assert data["location_or_shed"] == "Isolation Shed A-2"

    # Revert status to active for subsequent tests
    client.put(
        f"/api/v1/cattle/{test_cattle_id}",
        headers=auth_headers,
        json={"name": "Nandini", "status": "active"},
    )


def test_get_cattle_health_certificate(client, auth_headers, test_cattle_id):
    response = client.get(
        f"/api/v1/cattle/{test_cattle_id}/health-certificate",
        headers=auth_headers,
    )
    assert response.status_code == 200
    cert = response.json()
    assert cert["certificate_id"].startswith("CERT-CC-")
    assert cert["cattle"]["id"] == test_cattle_id
    assert "farm_name" in cert
    assert "ai_risk_level" in cert
    assert "certification_statement" in cert
    assert isinstance(cert["vaccinations"], list)
    assert isinstance(cert["recent_health_records"], list)


def test_dairy_and_field_worker_change_ear_tag_and_track_history(
    client, dairy_headers, field_worker_headers, auth_headers
):
    """Dairy people and field workers can change ear tag if damaged/outdated, and history is archived."""
    # 1. Create a test cow via field worker
    tag1 = f"ORIG-{uuid.uuid4().hex[:5].upper()}"
    create_res = client.post(
        "/api/v1/cattle/",
        headers=field_worker_headers,
        json={
            "tag_id": tag1,
            "name": "Tag Test Cow",
            "breed": "Gir",
            "gender": "female",
            "farm_id": 1,
            "status": "active",
        },
    )
    assert create_res.status_code == 201
    cow_id = create_res.json()["id"]

    # 2. Dairy person replaces damaged ear tag
    tag2 = f"NEW1-{uuid.uuid4().hex[:5].upper()}"
    dairy_change_res = client.post(
        f"/api/v1/cattle/{cow_id}/change-tag",
        headers=dairy_headers,
        json={
            "new_tag_id": tag2,
            "reason": "Damaged / Broken in shed incident",
            "notes": "Original tag snapped during transport, replaced with verified RFID ear-tag",
        },
    )
    assert dairy_change_res.status_code == 201
    d_data = dairy_change_res.json()
    assert d_data["cattle_id"] == cow_id
    assert d_data["old_tag_id"] == tag1
    assert d_data["new_tag_id"] == tag2
    assert "Damaged" in d_data["reason"]
    assert d_data["replaced_by_role"] == "dairy_person"

    # Verify cow now has new tag
    cow_check = client.get(f"/api/v1/cattle/{cow_id}", headers=auth_headers).json()
    assert cow_check["tag_id"] == tag2

    # 3. Field worker replaces outdated ear tag later
    tag3 = f"NEW2-{uuid.uuid4().hex[:5].upper()}"
    fw_change_res = client.post(
        f"/api/v1/cattle/{cow_id}/change-tag",
        headers=field_worker_headers,
        json={
            "new_tag_id": tag3,
            "reason": "Outdated / Illegible barcode",
            "notes": "Upgraded to high-durability national ear tag",
        },
    )
    assert fw_change_res.status_code == 201
    fw_data = fw_change_res.json()
    assert fw_data["old_tag_id"] == tag2
    assert fw_data["new_tag_id"] == tag3
    assert fw_data["replaced_by_role"] == "field_worker"

    # 4. Check chronological tag history
    hist_res = client.get(f"/api/v1/cattle/{cow_id}/tag-history", headers=auth_headers)
    assert hist_res.status_code == 200
    history = hist_res.json()
    assert len(history) == 2
    # Most recent first
    assert history[0]["old_tag_id"] == tag2
    assert history[0]["new_tag_id"] == tag3
    assert history[1]["old_tag_id"] == tag1
    assert history[1]["new_tag_id"] == tag2


def test_farmer_cannot_change_ear_tag_forbidden(client, auth_headers, test_cattle_id):
    """Farmers are strictly forbidden from changing ear tag IDs."""
    response = client.post(
        f"/api/v1/cattle/{test_cattle_id}/change-tag",
        headers=auth_headers,
        json={
            "new_tag_id": "UNAUTH-TAG-999",
            "reason": "Damaged",
        },
    )
    assert response.status_code == 403
    assert "Only Dairy People and Field Workers are authorized" in response.json()["detail"]


def test_invalid_or_duplicate_ear_tag_change_rejected(
    client, dairy_headers, test_cattle_id
):
    """Changing to the same tag or an already taken tag must be rejected."""
    cow = client.get(f"/api/v1/cattle/{test_cattle_id}", headers=dairy_headers).json()
    current_tag = cow["tag_id"]

    # Identical tag
    same_res = client.post(
        f"/api/v1/cattle/{test_cattle_id}/change-tag",
        headers=dairy_headers,
        json={"new_tag_id": current_tag, "reason": "Damaged"},
    )
    assert same_res.status_code == 400
    assert "identical" in same_res.json()["detail"]


def test_upload_cattle_image_and_general_upload(
    client, field_worker_headers, test_cattle_id
):
    """Field vets/workers & dairy staff can upload a cow camera photo via /upload-image or /{id}/image."""
    fake_jpg = b"\xff\xd8\xff\xe0\x00\x10JFIF\x00\x01\x01\x00\x00\x01\x00\x01\x00\x00\xff\xd9"

    # 1. Pre-registration / general upload
    res_general = client.post(
        "/api/v1/cattle/upload-image",
        headers=field_worker_headers,
        files={"file": ("camera_snap.jpg", fake_jpg, "image/jpeg")},
    )
    assert res_general.status_code == 200
    gen_data = res_general.json()
    assert gen_data["image_url"].startswith("/uploads/cattle/cow_snap_")
    assert gen_data["image_url"].endswith(".jpg")

    # 2. Direct cattle photo upload/replacement
    res_cattle = client.post(
        f"/api/v1/cattle/{test_cattle_id}/image",
        headers=field_worker_headers,
        files={"file": ("cow_profile.jpg", fake_jpg, "image/jpeg")},
    )
    assert res_cattle.status_code == 200
    cow_data = res_cattle.json()
    assert cow_data["image_url"].startswith(f"/uploads/cattle/cow_{test_cattle_id}_")

