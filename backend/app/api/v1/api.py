from fastapi import APIRouter
from app.api.v1.endpoints import auth, drivers, fleet, orders, missions, routing, dashboard, webhooks

api_router = APIRouter()

api_router.include_router(auth.router, prefix="/auth", tags=["auth"])
api_router.include_router(drivers.router, prefix="/drivers", tags=["drivers"])
api_router.include_router(fleet.router, prefix="/fleet", tags=["fleet"])
api_router.include_router(orders.router, prefix="/orders", tags=["orders"])
api_router.include_router(missions.router, prefix="/missions", tags=["missions"])
api_router.include_router(routing.router, prefix="/routing", tags=["routing"])
api_router.include_router(dashboard.router, prefix="/dashboard", tags=["dashboard"])
api_router.include_router(webhooks.router)
