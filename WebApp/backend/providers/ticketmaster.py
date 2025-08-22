import os
params = {
    "latlong": f"{CITY_LAT},{CITY_LON}",
    "radius": max(1, int(RADIUS_KM * 0.621371)),  # miles
    "unit": "miles",
    "sort": "date,asc",
    "size": 50,
}

async with httpx.AsyncClient(timeout=20) as client:
    r = await client.get(API, params=params)
    r.raise_for_status()
    data = r.json()
    events = []
    for ev in (data.get("_embedded", {}).get("events", [])):
        venues = (ev.get("_embedded", {}).get("venues", []))
        v = venues[0] if venues else {}
        lat = ((v.get("location") or {}).get("latitude") or CITY_LAT)
        lon = ((v.get("location") or {}).get("longitude") or CITY_LON)
        start = ev.get("dates", {}).get("start", {}).get("dateTime")
        # Ticketmaster often lacks explicit end; assume 3 hrs
        end_dt = (
            datetime.fromisoformat(start.replace("Z", "+00:00")) + timedelta(hours=3)
            if start
            else datetime.utcnow() + timedelta(hours=3)
        )
        events.append(
            {
                "source": "ticketmaster",
                "event": {
                    "id": ev.get("id"),
                    "title": ev.get("name"),
                    "description": (ev.get("info") or ev.get("pleaseNote")),
                    "start_time": start.replace("Z", "+00:00") if start else None,
                    "end_time": end_dt.isoformat(),
                    "ticket_link": ev.get("url"),
                    "updated_at": ev.get("dates", {}).get("start", {}).get("dateTime")
                    or start,
                },
                "venue": {
                    "id": v.get("id") or ev.get("id"),
                    "name": v.get("name") or "Unknown Venue",
                    "address": {
                        "localized_address_display": ", ".join(
                            filter(
                                None,
                                [
                                    (v.get("address") or {}).get("line1"),
                                    (v.get("city") or {}).get("name"),
                                    (v.get("state") or {}).get("stateCode"),
                                ],
                            )
                        ),
                        "city": (v.get("city") or {}).get("name"),
                    },
                    "latitude": float(lat),
                    "longitude": float(lon),
                    "image_url": None,
                    "categories": ["music", "venue"],
                    "price_level": None,
                },
            }
        )
    return events