"""FastAPI entry point. Browser requests arrive via the frontend's same-origin rewrite."""
import os
import sys
from contextvars import copy_context
from collections import Counter
from time import monotonic
from pathlib import Path
from typing import Literal
from uuid import UUID

sys.path.insert(0, str(Path(__file__).resolve().parent))

import httpx
from fastapi import FastAPI, HTTPException, Request, Response
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict, Field

from database import (call, create_session, persona, rpc, snapshot, subject,
                      pool, visible_cases, verified_user, timings)
from engine import clean, respond, SAFETY, INJECTION

app = FastAPI(openapi_url=None,docs_url=None,redoc_url=None)
COOKIE = "resolve_session"


class Command(BaseModel):
    model_config = ConfigDict(extra="forbid",strict=True)
    op: Literal["enter","end","reset","refresh","report","message","human","confirm","decline","rate",
                "acknowledge","note","recommend","disposition"]
    role: Literal["rider","support_agent","administrator"] = "rider"
    ref: str = Field(default="",pattern=r"^UAR-[0-9]{5}$")
    text: str = Field(default="",max_length=800)
    trip: str = Field(default="",max_length=100)
    request_id: str = Field(default="",max_length=36)
    note: str = Field(default="",max_length=500)
    rating: int = Field(default=0,ge=1,le=5)
    offer: str = Field(default="",max_length=36)
    revision: int | None = Field(default=None,ge=1)


@app.exception_handler(RequestValidationError)
async def invalid(request,exc):
    return JSONResponse({"detail":"Invalid request"},status_code=422)


def action(cmd,w,a):
    if cmd.op=="report":
        if a["role"]!="rider":
            raise HTTPException(403)
        text=clean(cmd.text)
        if not text or not cmd.trip.strip() or cmd.ref:
            raise HTTPException(422)
        try:
            key=str(UUID(cmd.request_id))
        except ValueError:
            raise HTTPException(422) from None
        route="safety" if SAFETY.search(text) else "human" if INJECTION.search(text) else "message"
        ticket=rpc("report_issue",p_subject=w,p_actor=a["id"],p_trip=cmd.trip,
                   p_request=key,p_text=text,p_route=route)
        if ticket["created"] and route=="message":
            # Reuse the saved, unscreened turn. A replay only retrieves the case.
            action(Command(op="message",ref=ticket["ref"],text=text),w,a)
        return ticket["ref"]
    if not cmd.ref:
        raise HTTPException(422)
    if cmd.op=="confirm":
        if a["role"]!="rider":
            raise HTTPException(403)
        # The existing procedure re-reads the actor, offer version, receipt and evidence under lock.
        rpc("visitor_step",p_subject=w,p_actor=a["id"],p_ref=cmd.ref,p_op="confirm",
            p_revision=0,p_body=dict(offer=str(UUID(cmd.offer))))
        return
    rows=call(f"/rest/v1/support_cases?workspace_id=eq.{w}&case_ref=eq.{cmd.ref}"
              "&messages.order=created_at.desc&messages.limit=1&messages.sender_type=eq.rider"
              "&select=revision,category,issue_key,rider_id,status,safety_status,escalations(completed_at),messages(content),"
              "trips(status,fare_paise,matched_at,cancelled_at,cancelled_by,platform_fault_verified,"
              "payments(status,amount_paise,currency,charge_type))")
    if not rows:
        raise HTTPException(404)
    c=rows[0]

    def step(op,body,revision=c["revision"]):
        return rpc("visitor_step",p_subject=w,p_actor=a["id"],p_ref=cmd.ref,p_op=op,
                   p_revision=revision,p_body=body)

    if cmd.op in ("acknowledge","note","recommend","disposition"):
        if a["role"]!="support_agent" or (cmd.op!="acknowledge" and not cmd.note.strip()):
            raise HTTPException(403)
        step(cmd.op,{"note":clean(cmd.note)})
        return
    if a["id"]!=c["rider_id"] or a["role"]!="rider":
        raise HTTPException(403)
    if cmd.op=="rate":
        if not cmd.rating:
            raise HTTPException(422)
        step("rate",dict(rating=cmd.rating))
    elif cmd.op=="decline":
        step("decline",{})
    elif cmd.op in ("message","human"):
        text=clean(cmd.text) if cmd.op=="message" else "Please have a person review this case."
        if not text:
            raise HTTPException(422)
        urgent=SAFETY.search(text) or c["safety_status"] in ("suspected","confirmed")
        op="safety" if urgent else "human" if cmd.op=="human" or INJECTION.search(text) else "message"
        same=bool(c["messages"]) and c["messages"][0]["content"]==text
        if same and c["safety_status"]=="unscreened" and op=="message":
            # Resume a turn that was saved before a provider or connection failure.
            rev=c["revision"]
        elif same and (c["status"]!="investigating" or cmd.revision!=c["revision"]):
            return
        else:
            if cmd.revision is not None and cmd.revision!=c["revision"] and not urgent:
                raise HTTPException(409)
            rev=step(op,dict(text="Please check this charge." if same and not urgent else text))
        if op!="message" or any(not e["completed_at"] for e in c["escalations"]):
            return
        report=c["issue_key"].startswith("report:")
        choice,body=respond(w,c,text,report=True) if report else respond(w,c,text)
        if timings.get() is not None:
            timings.get()["inference"]=body.get("latency_ms",0)
        try:
            if report:
                rpc("assess_report",p_subject=w,p_actor=a["id"],p_ref=cmd.ref,
                    p_revision=rev,p_category=body.pop("topic"),p_op=choice,p_body=body)
            else:
                step(choice,body,rev)
        except HTTPException as exc:
            if choice!="offer" or exc.status_code!=409:
                raise
            step("refer",dict(ai=False,reason="evidence_conflict"),rev)
    else:
        raise HTTPException(403)


def issue(response,session,secure):
    # Limit the refresh window even when provider tokens have a longer lifetime.
    opts=dict(httponly=True,secure=secure,samesite="strict",path="/")
    response.set_cookie(COOKIE,session["access_token"],max_age=max(1,min(session["expires_in"]-60,3540)),**opts)
    response.set_cookie("resolve_renew",session["refresh_token"],max_age=7200,**opts)


def renew(refresh):
    if not refresh or len(refresh)>4096:
        raise HTTPException(401)
    return call("/auth/v1/token?grant_type=refresh_token",{"refresh_token":refresh},"")


def current(token,refresh,response,secure):
    if token:
        try:
            return token,subject(token)
        except HTTPException as exc:
            if exc.status_code!=401 or not refresh:
                raise
    if refresh:
        session=renew(refresh)
        w=verified_user(session["user"])
        issue(response,session,secure)
        return session["access_token"],w
    return None,None


def expired(status):
    out=JSONResponse({"detail":"Session expired"},status_code=status,headers={"Cache-Control":"no-store"})
    for name in (COOKIE,"resolve_renew"):
        out.delete_cookie(name,path="/")
    return out


@app.post("/workspace")
def workspace(cmd:Command,request:Request,response:Response):
    response.headers["Cache-Control"]="private, no-store"
    origin=request.headers.get("origin")
    configured=os.getenv("FRONTEND_ORIGIN")
    if os.getenv("VERCEL") and not configured:
        raise HTTPException(503)
    allowed={configured} if configured else {"http://localhost:3000","http://127.0.0.1:3000","http://127.0.0.1:3100","http://127.0.0.1:3116"}
    if origin not in allowed or request.headers.get("content-type","").split(";")[0]!="application/json":
        raise HTTPException(403)
    started=monotonic()
    profile=Counter()
    tracker=timings.set(profile)
    try:
        secure=origin.startswith("https://")
        token,w=current(request.cookies.get(COOKIE),request.cookies.get("resolve_renew"),response,secure)
        if cmd.op=="end" and w:
            rpc("open_visitor",p_subject=w,p_role="rider",p_retire=True)
            return expired(200)
        if cmd.op in ("enter","reset"):
            if cmd.op=="reset" and not w:
                raise HTTPException(401)
            if not token or cmd.op=="reset":
                session=create_session(full=True)
                fresh=verified_user(session["user"])
                rpc("open_visitor",p_subject=fresh,p_role=cmd.role)
                if w:
                    rpc("open_visitor",p_subject=w,p_role="rider",p_retire=True)
                w=fresh
                token=session["access_token"]
                issue(response,session,secure)
            else:
                rpc("open_visitor",p_subject=w,p_role=cmd.role)
        if not w:
            raise HTTPException(401)
        # JWT-scoped reads can overlap. The service projection still requires the verified actor.
        visible=None
        if cmd.op!="report" and (cmd.op not in ("enter","reset") or cmd.role!="administrator"):
            visible=pool.submit(copy_context().run,visible_cases,token)
        actor=persona(token)
        reported=None
        if cmd.op not in ("enter","reset","refresh"):
            reported=action(cmd,w,actor)
        result=snapshot(w,token,actor,visible.result() if visible else None)
        if reported:
            if not any(c["ref"]==reported for c in result["cases"]):
                raise HTTPException(409)
            result["reported"]=reported
        profile["total"]=round((monotonic()-started)*1000)
        response.headers["Server-Timing"]=", ".join(f"{key};dur={value}" for key,value in profile.items())
        return result
    except HTTPException as exc:
        if exc.status_code==401:
            return expired(401)
        raise
    except (httpx.HTTPError,KeyError,ValueError,TypeError,IndexError):
        raise HTTPException(503,"Unavailable") from None
    finally:
        timings.reset(tracker)
