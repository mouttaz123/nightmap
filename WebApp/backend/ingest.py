import asyncio
from datetime import datetime, timedelta
from sqlalchemy.orm import Session
title=title,
description=desc,
start_time=start,
end_time=end,
tags=[],
ticket_link=ev.get("url") or ev.get("ticket_link"),
price_min=ev.get("price_min"),
price_max=ev.get("price_max"),
source=source,
updated_at=upd,
is_active=True,
)
db.add(existing_e)
else:
existing_e.title = title or existing_e.title
existing_e.description = desc or existing_e.description
existing_e.start_time = start
existing_e.end_time = end
existing_e.ticket_link = ev.get("url") or ev.get("ticket_link") or existing_e.ticket_link
existing_e.updated_at = upd
existing_e.is_active = True


async def upsert_events(now: datetime | None = None):
    now = now or datetime.utcnow()
    updated_after = now - timedelta(hours=12)

    provider_funcs = [eventbrite.fetch_events]
    if ticketmaster:
        provider_funcs.append(ticketmaster.fetch_events)
    if bandsintown:
        provider_funcs.append(bandsintown.fetch_events)

    db: Session = SessionLocal()
    try:
        for fetch in provider_funcs:
            rows = await fetch(updated_after)
            for row in rows:
                source = row.get("source", fetch.__module__.split(".")[-1])
                await _normalize_upsert(db, row, source)
        db.commit()
    finally:
        db.close()


async def run_once():
    await upsert_events()


if __name__ == "__main__":
    asyncio.run(run_once())