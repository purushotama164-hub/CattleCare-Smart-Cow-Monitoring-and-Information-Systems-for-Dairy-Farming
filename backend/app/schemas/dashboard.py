from typing import List
from pydantic import BaseModel


class DashboardStats(BaseModel):
    total_cattle: int
    active_cattle: int
    vaccinations_due: int
    pregnant_cows: int
    under_treatment: int


class ReminderItem(BaseModel):
    reminder_type: str  # "vaccination" or "calving"
    title: str
    description: str
    due_date: str
    days_remaining: int
    cattle_id: int
    tag_id: str


class DashboardResponse(BaseModel):
    stats: DashboardStats
    reminders: List[ReminderItem]