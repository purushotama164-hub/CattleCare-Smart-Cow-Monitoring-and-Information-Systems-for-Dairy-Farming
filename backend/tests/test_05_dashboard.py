"""Tests for Live Dashboard KPIs and Automated Reminders."""

def test_dashboard_summary(client, auth_headers):
    response = client.get("/api/v1/dashboard/summary", headers=auth_headers)
    assert response.status_code == 200
    data = response.json()
    assert "stats" in data
    assert "reminders" in data

    stats = data["stats"]
    assert "total_cattle" in stats
    assert "active_cattle" in stats
    assert "vaccinations_due" in stats
    assert "pregnant_cows" in stats
    assert "under_treatment" in stats
    assert stats["total_cattle"] >= 1
    assert stats["active_cattle"] >= 1

    reminders = data["reminders"]
    assert isinstance(reminders, list)
