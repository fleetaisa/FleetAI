from fastapi import APIRouter, Depends, HTTPException
from typing import List
from uuid import UUID
from app.schemas.order import OrderResponse, OrderCreate
from app.api.deps import get_current_user, RoleChecker
from app.core.database import get_db_connection
import asyncpg

router = APIRouter()

@router.get("/", response_model=List[OrderResponse])
async def list_orders(db: asyncpg.Connection = Depends(get_db_connection), user = Depends(RoleChecker(['admin', 'manager', 'dispatcher']))):
    rows = await db.fetch("SELECT id, tracking_number, pickup_address, delivery_address, priority, stop_type, committed_delivery_window_end, cod_amount, status, assigned_driver_id, created_at, updated_at FROM shipments")
    return [dict(row) for row in rows]

@router.post("/", response_model=OrderResponse)
async def create_order(order_in: OrderCreate, db: asyncpg.Connection = Depends(get_db_connection), user = Depends(RoleChecker(['admin', 'manager', 'dispatcher']))):
    try:
        row = await db.fetchrow(
            """
            INSERT INTO shipments (
                tracking_number, pickup_address, delivery_address, priority, stop_type,
                committed_delivery_window_end, cod_amount, pickup_geom, delivery_geom
            )
            VALUES (
                $1, $2, $3, $4, $5, $6, $7, 
                ST_SetSRID(ST_MakePoint($8, $9), 4326), 
                ST_SetSRID(ST_MakePoint($10, $11), 4326)
            )
            RETURNING id, tracking_number, pickup_address, delivery_address, priority, stop_type, committed_delivery_window_end, cod_amount, status, assigned_driver_id, created_at, updated_at
            """,
            order_in.tracking_number, order_in.pickup_address, order_in.delivery_address,
            order_in.priority.value, order_in.stop_type.value, order_in.committed_delivery_window_end,
            order_in.cod_amount, order_in.pickup_lon, order_in.pickup_lat,
            order_in.delivery_lon, order_in.delivery_lat
        )
        return dict(row)
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))