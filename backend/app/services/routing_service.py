import httpx
from fastapi import HTTPException
from app.core.config import settings
from typing import List

GOOGLE_MAPS_BASE_URL = "https://maps.googleapis.com/maps/api"

async def get_directions(origin: str, destination: str) -> dict:
    if not settings.GOOGLE_MAPS_API_KEY:
        raise HTTPException(status_code=500, detail="Google Maps API Key not configured on the backend.")

    url = f"{GOOGLE_MAPS_BASE_URL}/directions/json"
    params = {
        "origin": origin,
        "destination": destination,
        "key": settings.GOOGLE_MAPS_API_KEY
    }

    async with httpx.AsyncClient() as client:
        response = await client.get(url, params=params)
        
        if response.status_code != 200:
            raise HTTPException(status_code=response.status_code, detail="Error connecting to Google Maps Directions API")
            
        data = response.json()
        if data.get("status") != "OK":
            raise HTTPException(status_code=400, detail=data.get("error_message", data.get("status")))
            
        return data

async def get_distance_matrix(origins: List[str], destinations: List[str]) -> dict:
    if not settings.GOOGLE_MAPS_API_KEY:
        raise HTTPException(status_code=500, detail="Google Maps API Key not configured on the backend.")

    url = f"{GOOGLE_MAPS_BASE_URL}/distancematrix/json"
    params = {
        "origins": "|".join(origins),
        "destinations": "|".join(destinations),
        "key": settings.GOOGLE_MAPS_API_KEY
    }

    async with httpx.AsyncClient() as client:
        response = await client.get(url, params=params)
        
        if response.status_code != 200:
            raise HTTPException(status_code=response.status_code, detail="Error connecting to Google Maps Distance Matrix API")
            
        data = response.json()
        if data.get("status") != "OK":
            raise HTTPException(status_code=400, detail=data.get("error_message", data.get("status")))
            
        return data
