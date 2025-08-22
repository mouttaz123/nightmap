import os
from datetime import datetime, timedelta
from typing import Dict, List
import httpx


APP_ID = os.getenv("BANDSINTOWN_APP_ID")
CITY_NAME = os.getenv("CITY_NAME", "Boston")
CITY_LAT = float(os.getenv("CITY_LAT", "42.3601"))
CITY_LON = float(os.getenv("CITY_LON", "-71.0589"))


async def fetch_events(updated_after: datetime) -> List[Dict]:
    mock = not bool(APP_ID)
    if mock:
        now = datetime.utcnow()
        return [
            {
                "source": "bandsintown",
                "event": {
                    "id": f"bit-mock-{int(now.timestamp())}",
                    "title": "Indie Showcase at The Sinclair",
                    "description": "Local indie bands.",
                    "start_time": (now + timedelta(hours=4)).isoformat(),
                    "end_time": (now + timedelta(hours=7)).isoformat(),
                    "ticket_link": "https://example.com/sinclair",
                    "updated_at": now.isoformat(),
                },
                "venue": {
                    "id": "the-sinclair",
                    "name": "The Sinclair",
                    "address": {
                        "localized_address_display": "52 Church St, Cambridge, MA",
                        "city": "Cambridge",
                    },
                    "latitude": 42.3736,
                    "longitude": -71.1205,
                    "image_url": None,
                    "categories": ["live music", "bar"],
                    "price_level": 2,
                },
            }
        ]
    else:
        # Placeholder: To use Bandsintown in production, query per-artist or curated lists
        return []