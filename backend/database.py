"""Server-only Supabase client. No credential-bearing URLs or provider error bodies."""
import logging
import hashlib
import os
import secrets
from time import monotonic,sleep
from contextvars import ContextVar,copy_context
from concurrent.futures import ThreadPoolExecutor
from functools import lru_cache
from statistics import mean,median
from datetime import datetime,timedelta
import json
from collections import Counter
from pathlib import Path
from uuid import UUID

import httpx
from dotenv import dotenv_values
from fastapi import HTTPException

for name in ("httpx", "httpcore"):
    logging.getLogger(name).setLevel(logging.WARNING)

config = {**dotenv_values(Path(__file__).with_name(".env"), interpolate=False), **os.environ}
URL = config["SUPABASE_URL"].rstrip("/")
# Keep the dedicated project pinned without checking the configured endpoint into Git.
if hashlib.sha256(URL.encode()).hexdigest() != "14e1a956af3b162434343644e21e8452ad4b48c9ff9cee8ce09d5e69e2425550":
    raise RuntimeError("Unexpected project")
REFERENCE = "12fff3f7-ce51-55c3-9a48-3dcf9ff20bc6"
pool = ThreadPoolExecutor(max_workers=4)
timings = ContextVar("timings",default=None)
http = httpx.Client(timeout=httpx.Timeout(9,connect=5), follow_redirects=False, mounts={
    URL: httpx.HTTPTransport(retries=0,limits=httpx.Limits(keepalive_expiry=45))
})


def call(path, payload=None, token=None):
    headers = {"apikey": config["SUPABASE_PUBLISHABLE_KEY" if token is not None else "SUPABASE_SECRET_KEY"]}
    if token:
        headers["Authorization"] = "Bearer " + token
    start=monotonic()
    for attempt in range(2):
        try:
            r = http.request("GET" if payload is None else "POST", URL+path, json=payload, headers=headers)
            if payload is not None or attempt or r.status_code not in (502,503,504):
                break
        except httpx.TransportError as exc:
            # A failed connection precedes the HTTP request. Never replay a write after dispatch.
            if attempt or (payload is not None and not isinstance(exc,(httpx.ConnectError,httpx.ConnectTimeout))):
                raise
        sleep(.25)
    profile=timings.get()
    if profile is not None:
        stage="auth" if path.startswith("/auth") else "provision" if path.endswith("open_visitor") else "database"
        profile[stage]+=round(1000*(monotonic()-start))
    if not r.is_success:
        code = 401 if (token and r.status_code == 401) or (path.endswith("refresh_token") and r.status_code==400) else 429 if r.status_code == 429 else 409 if r.status_code == 400 else 503
        raise HTTPException(code, "Request rejected")
    return r.json() if r.content else None


def rpc(name, **args):
    return call("/rest/v1/rpc/"+name, args)


def create_session(*,full=False):
    # The project disables anonymous signup. Never send a confirmation or expose passwords.
    if len(call("/rest/v1/audit_logs?select=id&action=eq.workspace_provisioned&limit=30&created_at=gte."+
                cutoff())) >= 30:
        raise HTTPException(429)
    pair = dict(email="visitor-"+secrets.token_hex(16)+"@example.invalid", password=secrets.token_urlsafe(32)+"!2Az")
    call("/auth/v1/admin/users", dict(**pair,email_confirm=True,app_metadata={"resolve_demo":True}))
    session = call("/auth/v1/token?grant_type=password",pair,"")
    return session if full else (session["access_token"], session["expires_in"])


def cutoff():
    from datetime import datetime, timedelta, timezone
    return (datetime.now(timezone.utc)-timedelta(days=1)).strftime("%Y-%m-%dT%H:%M:%SZ")


def subject(token):
    if not token or len(token)>4096:
        raise HTTPException(401)
    return verified_user(call("/auth/v1/user",token=token))


def verified_user(user):
    w = str(UUID(user["id"]))
    if w == REFERENCE or user.get("app_metadata",{}).get("resolve_demo") is not True:
        raise HTTPException(403)
    return w


def persona(token):
    rows = call("/rest/v1/profiles?select=id,display_name,role,safety_authorized",token=token)
    if len(rows)!=1:
        raise HTTPException(401)
    return rows[0]


@lru_cache(maxsize=1)
def history():
    # Reference access is limited to aggregate source fields, never messages or identities.
    rows = call(f"/rest/v1/support_cases?workspace_id=eq.{REFERENCE}&data_origin=eq.historical"
                "&select=category,root_case_id,status,human_intervention,opened_at,resolved_at,escalations(queue_type),"
                "resolutions!resolutions_workspace_id_case_id_fkey(rating,feedback_invited_at),"
                "case_assessments!case_assessments_workspace_id_case_id_rider_id_issue_key_fkey(eligibility,verified_at,repeat_status)")
    cutoff=datetime.fromisoformat("2026-12-22T16:00:00+05:30")
    return {str(days):aggregate([r for r in rows if cutoff-timedelta(days=days)<datetime.fromisoformat(r["opened_at"])<=cutoff])
            for days in (7,14,30)}


def aggregate(rows):
    labels = [a for c in rows for a in c["case_assessments"]]
    ratings = [r["rating"] for c in rows for r in c["resolutions"] if r["rating"]]
    times=[((datetime.fromisoformat(c["resolved_at"])-datetime.fromisoformat(c["opened_at"])).total_seconds(),
            c["human_intervention"]) for c in rows if c["resolved_at"]]
    automatic=[t for t,human in times if not human]
    return dict(contacts=len(rows),roots=len(labels),eligible=sum(a["eligibility"]=="eligible" for a in labels),
                mature=sum(bool(a["verified_at"]) for a in labels),
                repeats=sum(a["repeat_status"]=="confirmed" and bool(a["verified_at"]) for a in labels),
                invites=sum(bool(r["feedback_invited_at"]) for c in rows for r in c["resolutions"]),
                referrals=sum(bool(c["escalations"]) for c in rows),
                mean_seconds=round(mean(t for t,_ in times),1) if times else None,
                median_auto=median(automatic) if automatic else None,
                completed=sum(c["status"]=="resolved" for c in rows),
                human=sum(c["human_intervention"] and c["status"]=="resolved" for c in rows),
                ratings=len(ratings),positive=sum(v>=4 for v in ratings),
                categories=Counter(c["category"] for c in rows))


def stats(w):
    live = call(f"/rest/v1/audit_logs?workspace_id=eq.{w}&select=action&action=in.(case_created,confirm,message,safety,rate,human)")
    periods=history()
    return dict(periods["30"],periods=periods,live=Counter(x["action"] for x in live))


def visible_cases(token):
    return call("/rest/v1/support_cases?select=id",token=token)


def snapshot(w,token,a,visible=None):
    role = a["role"]
    result = dict(role=role,preview=False,name=a["display_name"],cases=[],trips=[])
    if role=="administrator":
        metrics=pool.submit(copy_context().run,stats,w)
        runs = call("/rest/v1/evaluation_runs?select=run_ref,dataset_version,model_id,status,expected_case_count,"
                    "evaluation_results(passed,classification_correct,resolution_correct,latency_ms)"
                    "&order=started_at.desc.nullslast&limit=5", token=token)
        report=Path(__file__).with_name("benchmark.json")
        return dict(result,stats=metrics.result(),runs=runs,
                    benchmark=json.loads(report.read_text(encoding="utf8")) if report.exists() else None)
    if visible is None:
        visible = visible_cases(token)
    if not visible:
        return result
    ids = ",".join(str(UUID(c["id"])) for c in visible)
    rows = call(f"/rest/v1/support_cases?workspace_id=eq.{w}&id=in.({ids})&order=case_ref&select="
                "case_ref,category,status,opened_at,rider_id,revision,profiles(display_name),"
                "trips(trip_ref,city,pickup,destination,service_type,driver_name,vehicle_ref,distance_metres,"
                "trip_at,started_at,completed_at,cancelled_at,fare_paise,fare_components,"
                "payments(status,amount_paise,upi_reference,initiated_at)),"
                "messages(sender_type,content,created_at,visibility,response_source),"
                "escalations(queue_type,assigned_agent_id,completed_at),"
                "resolutions!resolutions_workspace_id_case_id_fkey(id,version,status,amount_paise,rating,simulated_refunds(refund_ref))")
    agent = role=="support_agent"
    for c in rows:
        if agent:
            if not any(e["assigned_agent_id"]==a["id"] for e in c["escalations"]):
                continue
            if c["category"]=="safety" and not a["safety_authorized"]:
                continue
        elif c["rider_id"]!=a["id"]:
            raise HTTPException(403)
        t = c["trips"]
        t["payments"].sort(key=lambda p:p["initiated_at"])
        if not any(trip["trip_ref"]==t["trip_ref"] for trip in result["trips"]):
            result["trips"].append(t)
        msgs = sorted(c["messages"],key=lambda m:m["created_at"])
        ticket = dict(ref=c["case_ref"],category=c["category"],opened=c["opened_at"],revision=c["revision"],
                      trip=t["trip_ref"],status=c["status"],rider=c["profiles"]["display_name"],
                      queue=next((e["queue_type"] for e in c["escalations"] if not e["completed_at"]
                                  and (c["category"]!="safety" or e["queue_type"]=="safety")),None),
                      messages=[dict(sender={"rider":"Rider","ai":"Groq AI · verified rules","system":"Deterministic support",
                                             "support_agent":"Support agent"}[m["sender_type"]],
                                     text=m["content"],at=m["created_at"]) for m in msgs if m["visibility"]=="public"])
        if agent:
            ticket["note"]="\n".join(m["content"] for m in msgs if m["visibility"]=="internal")
        if c["resolutions"]:
            r=max(c["resolutions"],key=lambda x:x["version"])
            ticket.update(amount=r["amount_paise"],rating=r["rating"])
            if r["status"]=="proposed" and not agent:
                ticket["offer"]=r["id"]
            receipt=r["simulated_refunds"]
            if receipt:
                ticket["receipt"]=(receipt[0] if isinstance(receipt,list) else receipt)["refund_ref"]
        result["cases"].append(ticket)
    return result
