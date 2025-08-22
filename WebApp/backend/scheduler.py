import os
from apscheduler.schedulers.asyncio import AsyncIOScheduler
from apscheduler.triggers.interval import IntervalTrigger
from datetime import datetime
from .ingest import upsert_events


SCHEDULE_MINUTES = int(os.getenv("SCHEDULE_MINUTES", "10"))


scheduler = AsyncIOScheduler()
scheduler.add_job(
    upsert_events,
    trigger=IntervalTrigger(minutes=SCHEDULE_MINUTES),
    id="poll-providers",
    name="Poll provider APIs for new/updated events",
    replace_existing=True,
)