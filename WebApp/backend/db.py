import os
from typing import List, Optional
from datetime import datetime
from pydantic import BaseModel

city: str
lat: float
lon: float
categories: List[str] = []
price_level: Optional[int] = None
image_url: Optional[str] = None


class Config:
    from_attributes = True


class EventOut(BaseModel):
    id: str
    venue_id: str
    title: str
    description: Optional[str] = None
    start_time: datetime
    end_time: datetime
    tags: List[str] = []
    ticket_link: Optional[str] = None
    price_min: Optional[float] = None
    price_max: Optional[float] = None
    source: str
    updated_at: datetime
    venue: "VenueOut"

    class Config:
        from_attributes = True