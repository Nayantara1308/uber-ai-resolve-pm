"""Hosted targeted regression. Run from repo root with --hosted. No inference needed."""
from live_workflows import visitor,send,case,COOKIE,db
from unittest.mock import patch
from concurrent.futures import ThreadPoolExecutor
from threading import Barrier
from pathlib import Path
import sys
import time
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from data.generate import generate,AS_OF
from datetime import datetime,timedelta
from statistics import mean,median


def compare(stats):
    for days,period in stats["periods"].items():
        start=AS_OF-timedelta(days=int(days))
        contacts=[x for x in generate()["cases"] if not x["scenario"] and
                  start<datetime.fromisoformat(x["opened"])<=AS_OF]
        completed=[x for x in contacts if x["done"]]
        durations=[(datetime.fromisoformat(x["done"])-datetime.fromisoformat(x["opened"])).total_seconds()
                   for x in completed]
        auto=[t for t,x in zip(durations,completed) if not x["ack"]]
        roots=[x for x in contacts if not x["root"]]
        check=dict(contacts=len(contacts),roots=len(roots),eligible=sum(x["eligible"] for x in roots),
                   mature=sum(bool(x["done"]) for x in roots),repeats=sum(x["repeated"] for x in roots),
                   invites=len(completed),ratings=sum(bool(x["rating"]) for x in completed),
                   positive=sum((x["rating"] or 0)>=4 for x in completed),completed=len(completed),
                   human=len(completed)-len(auto),referrals=sum(bool(x["queue"]) for x in contacts),
                   mean_seconds=round(mean(durations),1) if durations else None,
                   median_auto=median(auto) if auto else None)
        assert all(period[k]==v for k,v in check.items())
        assert sum(period["categories"].values())==len(contacts)
        print("History window",days,check,flush=True)


def run():
    client=visitor()
    test_workspace=None
    try:
        data=send(client,"enter")
        old=client.cookies[COOKIE]
        test_workspace=db.subject(old)
        refresh=client.cookies["resolve_renew"]
        client.cookies.delete(COOKIE)
        data=send(client,"refresh")
        assert db.subject(client.cookies[COOKIE])==test_workspace
        assert client.cookies["resolve_renew"]!=refresh
        print("Renewed in same workspace",flush=True)
        c=case(data,"84920")
        fields=dict(text=c["messages"][0]["text"],revision=c["revision"])
        with patch("engine.infer",return_value=(None,dict(reason="test_outage"))) as provider:
            c=case(send(client,"message","84920",**fields),"84920")
            assert c["amount"]==34200 and len({m["text"] for m in c["messages"]})==len(c["messages"])
            send(client,"message","84920",expected=409,**fields)
            assert provider.call_count==1
        barrier=Barrier(2)
        def confirm(_):
            other=visitor()
            other.cookies.set(COOKIE,client.cookies[COOKIE])
            barrier.wait(timeout=10)
            return case(send(other,"confirm","84920",offer=c["offer"]),"84920")["receipt"]
        with ThreadPoolExecutor(max_workers=2) as pool:
            assert len(set(pool.map(confirm,range(2))))==1
        ledger=db.call("/rest/v1/simulated_refunds?select=id&workspace_id=eq."+test_workspace)
        assert len(ledger)==2  # One prior fixture plus the new correction.
        print("Message retry and two concurrent confirmations passed",flush=True)
        send(client,"rate","84920",rating=4)
        send(client,"message","84922",text="I felt unsafe on this ride")
        with patch("engine.infer",return_value=(None,dict(reason="test_outage"))):
            for ref in ("84921","84923"):
                t=case(data,ref)
                result=case(send(client,"message",ref,text=t["messages"][0]["text"],revision=t["revision"]),ref)
                if ref=="84921":
                    assert result["amount"]==5000
                    assert "DEMO-" not in result["messages"][-1]["text"]
                else:
                    assert result["status"]=="resolved" and not result.get("offer")
        send(client,"note","84927",expected=403,note="not allowed")
        agent=send(client,"enter",role="support_agent")
        assert case(agent,"84922")["queue"]=="safety"
        send(client,"note","84922",note="Synthetic investigation")
        admin=send(client,"enter",role="administrator")
        assert not admin["cases"] and not admin["trips"]
        assert admin["stats"]["live"]==dict(confirm=1,rate=1,safety=1,message=3)
        compare(admin["stats"])
        print("Live counters and role restrictions passed",flush=True)
        send(client,"end")
        assert not client.cookies.get(COOKIE) and not client.cookies.get("resolve_renew")
        assert db.call("/rest/v1/profiles?select=id",token=old)==[]
        send(client,"refresh",expected=401)
        print("Retired, no RLS access on old token",flush=True)
        test_workspace=None
    finally:
        if test_workspace:
            db.rpc("open_visitor",p_subject=test_workspace,p_role="rider",p_retire=True)


if __name__=="__main__" and sys.argv[1:]==["--hosted"]:
    try:
        run()
    except Exception as e:
        import traceback
        print(type(e).__name__,getattr(e,"status_code",None),
              [(f.name,f.lineno) for f in traceback.extract_tb(e.__traceback__)][-5:])
        if isinstance(e,AssertionError) and e.args:
            print(e.args[0])
        sys.exit(1)
