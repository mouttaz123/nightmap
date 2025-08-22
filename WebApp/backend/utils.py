import re

{
    "name": {"text": "Live Jazz at The Beehive"},
    "description": {"text": "Nightly jazz with local bands."},
    "start": {"utc": (now + timedelta(hours=2)).isoformat()},
    "end": {"utc": (now + timedelta(hours=5)).isoformat()},
    "url": "https://example.com/tickets",
    "changed": now.isoformat(),
    "venue": {
        "id": "beehive-venue",
        "name": "The Beehive",
        "address": {"localized_address_display": "541 Tremont St, Boston, MA"},
        "latitude": CITY_LAT,
        "longitude": CITY_LON,
        "image_url": None,
        "categories": ["bar", "live music"],
        "price_level": 2,
    },
}

else:
    headers = {"Authorization": f"Bearer {TOKEN}"}
    params = {
        "location.latitude": CITY_LAT,
        "location.longitude": CITY_LON,
        "location.within": f"{int(RADIUS_KM)}km",
        "expand": "venue",
        "sort_by": "date",
        "include_all_series_instances": "true",
        "changed_since": int(updated_after.timestamp()),
    }
    async with httpx.AsyncClient(timeout=20) as client:
        r = await client.get(API, headers=headers, params=params)
        r.raise_for_status()
        data = r.json()
        events = []
        for ev in data.get("events", []):
            v = ev.get("venue") or {}
            events.append({"event": ev, "venue": v})
        return events