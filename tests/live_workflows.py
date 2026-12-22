"""Opt-in hosted smoke suite. Creates synthetic Auth subjects, then retires their personas."""
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from threading import Barrier

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"backend"))
from fastapi.testclient import TestClient
from app import app, COOKIE
import database as db

ORIGIN="http://127.0.0.1:3100"
def visitor():
    return TestClient(app,base_url=ORIGIN,headers={"Origin":ORIGIN},raise_server_exceptions=False)


def send(client,op,ref="",expected=200,**fields):
    if ref:
        fields["ref"]="UAR-"+ref
    response=client.post("/workspace",json=dict(op=op,**fields))
    if response.status_code!=expected:
        raise AssertionError((op,ref,response.status_code))
    for k in ("SUPABASE_SECRET_KEY","GROQ_API_KEY","SUPABASE_PUBLISHABLE_KEY"):
        assert db.config[k] not in response.text
    return response.json()


def case(view,ref):
    return next(c for c in view["cases"] if c["ref"]=="UAR-"+ref)


def run():
    first,other=visitor(),visitor()
    sessions=[]
    try:
        send(first,"refresh",expected=401)
        send(first,"enter",expected=422,workspace_id="foreign")
        for client in (first,other):
            view=send(client,"enter")
            assert len(view["cases"])==7 and all("note" not in c for c in view["cases"])
            sessions.append(db.subject(client.cookies[COOKIE]))
        assert len(set(sessions))==2 and db.REFERENCE not in sessions
        send(first,"note","84927",expected=403,note="Forbidden")
        assert case(view,"84926")["receipt"]
        print("Auth isolation, role checks and prior receipt passed",flush=True)
        c=case(send(first,"message","84920",text="I paid twice for this ride. Check the duplicate UPI payment."),"84920")
        assert c.get("offer") and c["amount"]==34200
        print("Duplicate response source",c["messages"][-1]["sender"],flush=True)
        send(other,"confirm","84920",offer=c["offer"],expected=409)
        barrier=Barrier(2)
        def confirm(_):
            independent=visitor()
            independent.cookies.set(COOKIE,first.cookies[COOKIE])
            barrier.wait(timeout=10)
            return case(send(independent,"confirm","84920",offer=c["offer"]),"84920")["receipt"]
        with ThreadPoolExecutor(max_workers=2) as pool:
            assert len(set(pool.map(confirm,range(2))))==1
        assert len(db.call("/rest/v1/simulated_refunds?select=id&workspace_id=eq."+sessions[0]))==2
        assert case(send(first,"rate","84920",rating=5),"84920")["rating"]==5
        print("Concurrent confirmations returned one receipt, one new ledger entry and feedback passed",flush=True)
        # Force a real provider outage path without sending extra requests.
        import engine
        original=engine.infer
        engine.infer=lambda *args:(None,{"reason":"test_outage"})
        try:
            for ref,question in [("84921","Check the cancellation fee"),("84922","Explain my cancellation fee"),("84923","Check the pending payment")]:
                ticket=case(send(first,"message",ref,text=question),ref)
                if ref=="84921":
                    assert ticket["amount"]==5000
                    assert case(send(first,"confirm",ref,offer=ticket["offer"]),ref)["receipt"]
                else:
                    assert ticket["status"]=="resolved" and not ticket.get("receipt")
            assert case(send(first,"refresh"),"84924")["queue"]=="financial"
            offer=case(send(other,"message","84920",text="Check the duplicate payment"),"84920")["offer"]
            assert case(send(other,"message","84920",text="I was threatened. I feel unsafe."),"84920")["queue"]=="safety"
            send(other,"confirm","84920",offer=offer,expected=409)
            print("Cancellation boundary, pending, missing, safety freeze and stale consent passed",flush=True)
        finally:
            engine.infer=original
        view=send(first,"enter",role="support_agent")
        assert len(view["cases"])==3
        send(first,"acknowledge","84935")
        send(first,"recommend","84935",note="Disallowed",expected=409)
        send(first,"disposition","84935",note="Simulated review completed")
        send(first,"note","84927",note="Private follow up")
        send(first,"recommend","84927",note="Please recheck")
        view=send(first,"enter",role="rider")
        assert "Private follow up" not in str(view) and case(view,"84927")["offer"]
        view=send(first,"enter",role="administrator")
        assert view["stats"]["contacts"]==100 and not view["cases"]
        print("Human review, recommendations, safety disposition and analytics passed",flush=True)
        old=first.cookies[COOKIE]
        view=send(first,"reset")
        sessions.append(db.subject(first.cookies[COOKIE]))
        assert case(view,"84920")["status"]=="investigating"
        assert not db.call("/rest/v1/profiles?select=id",token=old)
        assert case(send(other,"refresh"),"84920")["queue"]=="safety"
        print("Reset isolation passed",flush=True)
    finally:
        for w in set(sessions):
            db.rpc("open_visitor",p_subject=w,p_role="rider",p_retire=True)


if __name__=="__main__":
    if sys.argv[1:]!=["--hosted"]:
        raise SystemExit("Use --hosted only for the dedicated demo project")
    try:
        run()
    except Exception as exc:
        import traceback
        print(type(exc).__name__,getattr(exc,"status_code",None),
              [(f.name,f.lineno) for f in traceback.extract_tb(exc.__traceback__)][-5:])
        if isinstance(exc,AssertionError) and exc.args:
            print(exc.args[0])
        sys.exit(1)
