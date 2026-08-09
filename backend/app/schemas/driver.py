from pydantic import BaseModel
from typing import Optional
from uuid import UUID
from datetime import datetime
from enum import Enum

class ShiftStatus(str, Enum):
    off_duty = 'off_duty'
    on_duty = 'on_duty'
    in_transit = 'in_transit'
    break_time = 'break'

class DriverBase(BaseModel):
    user_id: UUID
    shift_status: ShiftStatus = ShiftStatus.off_duty
    is_on_return_trip: bool = False
    current_heading: Optional[float] = None

class DriverCreate(DriverBase):
    pass

class DriverResponse(DriverBase):
    id: UUID
    last_ping_at: Optional[datetime]
    updated_at: datetime
    # We will represent location as GeoJSON or lat/lon dict in response
    current_location: Optional[dict] = None

    class Config:
        from_attributes = True

class TelemetryUpdate(BaseModel):
    latitude: float
    longitude: float
    speed_kmh: float = 0.0
    heading_degrees: Optional[float] = None
