from fastapi import APIRouter, Depends, HTTPException
from typing import List
from uuid import UUID
from app.schemas.driver import DriverResponse, DriverCreate, TelemetryUpdate
from app.api.deps import get_current_user, RoleChecker
from app.core.database import get_db_connection
import asyncpg

router = APIRouter()

@router.get("/", response_model=List[DriverResponse])
async def list_drivers(db: asyncpg.Connection = Depends(get_db_connection), user = Depends(RoleChecker(['admin', 'manager', 'dispatcher']))):
    rows = await db.fetch("SELECT id, user_id, shift_status, is_on_return_trip, current_heading, last_ping_at, updated_at FROM drivers")
    return [dict(row) for row in rows]

@router.post("/", response_model=DriverResponse)
async def create_driver(driver_in: DriverCreate, db: asyncpg.Connection = Depends(get_db_connection), user = Depends(RoleChecker(['admin', 'manager']))):
    try:
        row = await db.fetchrow(
            """
            INSERT INTO drivers (user_id, shift_status, is_on_return_trip, current_heading)
            VALUES ($1, $2, $3, $4)
            RETURNING id, user_id, shift_status, is_on_return_trip, current_heading, last_ping_at, updated_at
            """,
            driver_in.user_id, driver_in.shift_status.value, driver_in.is_on_return_trip, driver_in.current_heading
        )
        return dict(row)
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.post("/{driver_id}/telemetry")
async def ingest_telemetry(driver_id: UUID, telemetry: TelemetryUpdate, db: asyncpg.Connection = Depends(get_db_connection), user = Depends(RoleChecker(['admin', 'driver']))):
    # This is a stub for telemetry ingestion updating drivers location and adding to vehicle_telemetry
    # In production, we'd use PostGIS functions: ST_SetSRID(ST_MakePoint(lon, lat), 4326)
    return {"status": "Telemetry received", "driver_id": driver_id}