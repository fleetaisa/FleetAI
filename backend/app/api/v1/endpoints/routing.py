from fastapi import APIRouter, Query, Depends
from typing import List, Any
from app.services.routing_service import get_directions, get_distance_matrix

router = APIRouter()

@router.get("/directions", response_model=Any)
async def fetch_directions(
    origin: str = Query(..., description="The origin location (address, coordinates, or Place ID)"),
    destination: str = Query(..., description="The destination location (address, coordinates, or Place ID)")
):
    """
    Proxy request to Google Maps Directions API.
    """
    return await get_directions(origin, destination)

@router.get("/distance-matrix", response_model=Any)
async def fetch_distance_matrix(
    origins: List[str] = Query(..., description="List of origins"),
    destinations: List[str] = Query(..., description="List of destinations")
):
    """
    Proxy request to Google Maps Distance Matrix API.
    """
    return await get_distance_matrix(origins, destinations)