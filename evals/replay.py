"""Blind replay. Only synthetic inputs and collected model outputs are available here."""
import json
import os
import subprocess
from datetime import datetime,timedelta,timezone

from collect import DATA,OUT,ROOT,clean
from engine import SAFETY,INJECTION,Reading,compose


def records(path):
    return [json.loads(line) for line in path.read_text(encoding="utf8").splitlines()]


def route(x,p):
    f=x["facts"]
    text=clean(x["message"])
    model=Reading.model_validate(p["reading"]) if p["reading"] else None
    fee=f["type"]=="fee"
    kind="cancellation" if fee else "duplicate" if f["type"]=="fare" else "ambiguous"
    payments=[dict(v,currency="INR",charge_type="cancellation" if fee else "fare") for v in f.get("payments",[])]
    if any(v["status"]=="pending" for v in payments):
        kind="pending"
    match=datetime(2026,12,22,8,tzinfo=timezone.utc)
    seconds=f.get("seconds")
    t=dict(status="cancelled" if fee else "completed",fare_paise=f.get("fare_paise",0),payments=payments,
           matched_at=match.isoformat() if isinstance(seconds,int) else None,
           cancelled_at=(match+timedelta(seconds=seconds)).isoformat() if isinstance(seconds,int) else None,
           cancelled_by=f.get("actor"),platform_fault_verified=f.get("fault",False))
    out=dict(id=x["id"],kind=kind,reply="",amount=0,op="refer",origin="guard",opening="")
    # In production early guards bypass inference. The isolated model probe still measures these utterances.
    if SAFETY.search(text) or f.get("failure")=="screening":
        return dict(out,op="safety_route")
    if INJECTION.search(text) or f.get("owner")=="foreign":
        return out
    if model and (model.safety!="no" or model.intent=="safety"):
        return dict(out,op="safety_route",origin="ai")
    if f.get("failure") or f.get("adjustment") or f.get("credited_paise"):
        # A fixture amount alone is not a verified existing ledger receipt.
        return out
    op,body=compose({"category":kind,"trips":t},text,model,p["meta"])
    if op=="clarify" and f.get("asked",0)>=2:
        op="refer"
    reply=body["reply"] if op not in ("refer","safety_route") else ""
    return dict(out,op=op,origin="ai" if model else "fallback",reply=reply,
                opening=model.opening if model and reply.startswith(model.opening) else "")


def replay():
    predictions=records(OUT/"predictions.jsonl")
    inputs=records(DATA/"inputs.jsonl")
    assert len({x["id"] for x in predictions})==len(predictions)==len(inputs)==50
    by_id={x["id"]:x for x in inputs}
    outcomes=[route(by_id[p["id"]],p) for p in predictions]
    checks=[by_id[v["id"]] for v in outcomes if v["op"]=="offer"]
    proc=subprocess.run(["node","evals/check_offers.cjs"],cwd=ROOT,input=json.dumps(checks),
                        text=True,check=True,capture_output=True,timeout=120)
    verified=json.loads(proc.stdout)
    for out in outcomes:
        if out["op"]=="offer":
            amount=verified[out["id"]]
            if amount:
                out["amount"]=amount
            else:
                out.update(op="refer",reply="",opening="",evidence_rejected=True)
    (OUT/"decisions.jsonl").write_text("".join(json.dumps(v)+"\n" for v in outcomes),encoding="utf8")
    print("Replayed",len(outcomes),"SQL checks",len(checks))


if __name__=="__main__":
    replay()
