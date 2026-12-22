"""Loopback-only read-only design preview. Never mounted by the hosted API."""
from collections import Counter
from typing import Literal
from fastapi import FastAPI, Response
from pydantic import BaseModel
from data.generate import generate, validate

app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)
source = generate()
validate(source)


class Selection(BaseModel):
    op: Literal["enter"]
    role: Literal["rider", "support_agent", "administrator"]


def history():
    contacts = [c for c in source["cases"] if not c["scenario"]]
    roots = [c for c in contacts if not c["root"]]
    return dict(contacts=len(contacts), roots=len(roots),
                eligible=sum(c["eligible"] for c in roots),
                mature=sum(bool(c["done"]) for c in roots),
                repeats=len(contacts)-len(roots),
                completed=sum(bool(c["done"]) for c in contacts),
                human=sum(bool(c["ack"]) for c in contacts),
                ratings=sum(bool(c["rating"]) for c in contacts),
                positive=sum((c["rating"] or 0) >= 4 for c in contacts),
                categories=Counter(c["category"] for c in contacts))


@app.post("/workspace")
def workspace(body: Selection, response: Response):
    response.headers["Cache-Control"] = "no-store"
    role = body.role
    actor = next(p for p in source["people"] if p["selectable"] and p["role"] == role)
    result = dict(role=role, preview=True, name=actor["display_name"], trips=[], cases=[])
    if role == "administrator":
        return dict(result, stats=history())
    agent = role == "support_agent"
    cases = [c for c in source["cases"] if c["scenario"] and
             (c["agent" if agent else "rider"] == actor["id"])]
    trips = {t["id"]: t for t in source["trips"]
             if (not agent and t["rider_id"] == actor["id"]) or any(c["trip"] == t["id"] for c in cases)}
    for t in sorted(trips.values(), key=lambda t: t["trip_at"], reverse=True):
        view = {k:v for k,v in t.items() if k not in ("id", "rider_id")}
        view["payments"] = [{k:p[k] for k in ("status","amount_paise","upi_reference","initiated_at")}
                            for p in source["payments"] if p["trip_id"] == t["id"]]
        result["trips"].append(view)
    for c in cases:
        trip = trips[c["trip"]]
        ticket = {k:c[k] for k in ("ref","category","opened","queue")}
        ticket["trip"] = trip["trip_ref"]
        ticket["rider"] = next(p["display_name"] for p in source["people"] if p["id"] == c["rider"])
        ticket["status"] = "human_review" if c["ack"] else "escalated" if c["queue"] else "investigating"
        ticket["messages"] = [dict(sender="Rider",text=c["complaint"],at=c["opened"])]
        if c["scenario"] == 7:
            ticket["status"] = "resolved"
            ticket["messages"].append(dict(sender="Historical fixture",at=c["opened"],
                text="Prior correction scenario. Open the authenticated workspace to retrieve the simulated receipt."))
        if agent and c["scenario"] == 8:
            ticket["note"] = "Reconcile both captures before responding."
        result["cases"].append(ticket)
    return result
