import logging
import os
from typing import Optional

from fastapi import APIRouter, BackgroundTasks, Depends, Header, HTTPException, status
from pydantic import BaseModel
import asyncpg

from app.core.database import Database
from app.core.config import settings

# Configure structured logging
logger = logging.getLogger(__name__)
logger.setLevel(logging.INFO)

# Initialize APIRouter
router = APIRouter(prefix="/webhooks", tags=["Webhooks"])


class LogestechsPayload(BaseModel):
    """Strict Pydantic model for incoming JSON payload."""
    packageId: int
    newStatus: str
    BundleId: Optional[str] = None


async def verify_api_key(x_api_key: str = Header(None, alias="X-Api-Key")) -> str:
    """Dependency to validate the custom authentication header."""
    expected_key = settings.LOGESTECHS_WEBHOOK_SECRET
    
    if not x_api_key or x_api_key != expected_key:
        logger.warning("Unauthorized webhook access attempt: Missing or invalid API key.")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or missing X-Api-Key header",
            headers={"WWW-Authenticate": "ApiKey"},
        )
    return x_api_key


def map_logestechs_status(logestechs_status: str) -> str:
    """Map Logestechs external statuses to our internal shipment_status ENUM."""
    mapping = {
        'ACCEPTED_BY_DRIVER_AND_PENDING_PICKUP': 'assigned',
        'PICKED_UP': 'picked_up',
        'IN_TRANSIT': 'in_transit',
        'DELIVERED': 'delivered',
        'FAILED': 'failed',
        'DELAYED': 'delayed',
        'CANCELLED': 'cancelled',
    }
    return mapping.get(logestechs_status.upper(), 'in_transit')


async def process_webhook_background(payload: LogestechsPayload) -> None:
    """
    Background worker for processing Logestechs webhook payload.
    Ensures idempotency and updates database without blocking main thread.
    """
    logger.info(f"Background task started for logestechs packageId: {payload.packageId}")
    
    try:
        if Database.pool is None:
            logger.error("Database pool is not initialized.")
            return

        async with Database.pool.acquire() as conn:
            
            # Map external status to internal enum
            internal_status = map_logestechs_status(payload.newStatus)
            logestechs_id_str = str(payload.packageId)
            
            # 1. Check if shipment exists by logestechs_order_id
            shipment = await conn.fetchrow(
                "SELECT id, status FROM shipments WHERE logestechs_order_id = $1", 
                logestechs_id_str
            )
            
            if not shipment:
                logger.error(f"Shipment with logestechs_order_id {logestechs_id_str} not found in DB. Discarding update.")
                return
            
            # 2. Idempotency Check
            if shipment["status"] == internal_status:
                logger.info(f"Idempotency check: Shipment {logestechs_id_str} already has status '{internal_status}'. Skipping.")
                return
                
            # 3. Update the shipment
            # Cast to the ENUM type explicitly for asyncpg
            await conn.execute(
                "UPDATE shipments SET status = $1::shipment_status WHERE id = $2",
                internal_status, shipment["id"]
            )
            logger.info(f"Successfully updated shipment {logestechs_id_str} to '{internal_status}'.")

    except asyncpg.PostgresError as db_err:
        logger.error(f"Database error while processing webhook for packageId {payload.packageId}: {db_err}")
    except Exception as e:
        logger.exception(f"Unexpected error processing webhook for packageId {payload.packageId}: {e}")

@router.post("/logestechs", status_code=status.HTTP_200_OK)
async def receive_logestechs_webhook(
    payload: LogestechsPayload,
    background_tasks: BackgroundTasks,
    api_key: str = Depends(verify_api_key),
) -> dict:
    """
    Webhook endpoint for Logestechs.
    Validates payload and API key, then offloads processing to a background task
    to prevent thundering herd and timeouts.
    """
    # Offload actual db writes/logic
    background_tasks.add_task(process_webhook_background, payload)
    
    # Return 200 OK immediately
    return {
        "status": "success", 
        "message": "Webhook received and processing in background."
    }
