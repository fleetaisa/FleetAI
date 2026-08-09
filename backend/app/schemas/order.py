from pydantic import BaseModel
from typing import Optional
from uuid import UUID
from datetime import datetime
from enum import Enum

class ShipmentPriority(str, Enum):
    standard = 'standard'
    priority_bullet = 'priority_bullet'

class ShipmentStatus(str, Enum):
    draft = 'draft'
    assigned = 'assigned'
    picked_up = 'picked_up'
    in_transit = 'in_transit'
    delivered = 'delivered'
    failed = 'failed'
    delayed = 'delayed'
    cancelled = 'cancelled'

class StopCategory(str, Enum):
    warehouse = 'warehouse'
    store = 'store'
    customer = 'customer'
    cod_customer = 'cod_customer'

class OrderBase(BaseModel):
    tracking_number: str
    pickup_address: str
    delivery_address: str
    priority: ShipmentPriority = ShipmentPriority.standard
    stop_type: StopCategory = StopCategory.customer
    committed_delivery_window_end: datetime
    cod_amount: float = 0.0

class OrderCreate(OrderBase):
    pickup_lat: float
    pickup_lon: float
    delivery_lat: float
    delivery_lon: float

class OrderResponse(OrderBase):
    id: UUID
    status: ShipmentStatus
    assigned_driver_id: Optional[UUID]
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True
