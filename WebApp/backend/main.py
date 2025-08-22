import os

@app.get("/events/nearby", response_model=list[EventOut])
def events_nearby(
    lat: float,
    lon: float,
    radius_km: float = 10,
    hours_ahead: int = Query(6, description="Window ahead to consider"),
):
    db: Session = SessionLocal()
    try:
        now = datetime.utcnow()
        window_end = now + timedelta(hours=hours_ahead)
        q = (
            select(Event)
            .where(Event.start_time <= window_end)
            .where(Event.end_time >= now)
            .where(Event.is_active == True)
        )
        events = db.execute(q).scalars().all()

        # Filter by distance in Python (SQLite lacks geospatial by default)
        out = []
        for e in events:
            v = db.get(Venue, e.venue_id)
            if not v:
                continue
            d_km = haversine((lat, lon), (v.lat, v.lon))
            if d_km <= radius_km:
                e.venue = v
                out.append(e)

        # Simple recency/distance ranking
        out.sort(
            key=lambda ev: (
                ev.start_time,
                haversine((lat, lon), (ev.venue.lat, ev.venue.lon)),
            )
        )
        return out
    finally:
        db.close()


@app.get("/venues/nearby", response_model=list[VenueOut])
def venues_nearby(
    lat: float,
    lon: float,
    radius_km: float = 10,
):
    db: Session = SessionLocal()
    try:
        venues = db.query(Venue).all()
        res = []
        for v in venues:
            d_km = haversine((lat, lon), (v.lat, v.lon))
            if d_km <= radius_km:
                res.append(v)
        return res
    finally:
        db.close()