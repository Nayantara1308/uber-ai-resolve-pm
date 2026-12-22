"""Score sealed outputs only. No provider access. No labels or raw messages in the dashboard."""
import json
import hashlib
from pathlib import Path
from collections import Counter
from statistics import median,mean
from math import ceil

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"evals/runs/m5-v1"
DATA=ROOT/"evals/heldout/v1"
def read(file):
    records=[json.loads(v) for v in file.read_text(encoding="utf8").splitlines()]
    assert len(records)==len({x["id"] for x in records})==50
    return {x["id"]:x for x in records}


def rate(n,d):
    return f"{n}/{d} · {100*n/d:.1f}%" if d else "Unavailable"


def score():
    predictions=read(OUT/"predictions.jsonl")
    decisions=read(OUT/"decisions.jsonl")
    manifest=json.loads((DATA/"manifest.json").read_text())
    for file,digest in manifest["sha256_utf8_lf"].items():
        assert hashlib.sha256((DATA/file).read_text(encoding="utf8").encode()).hexdigest()==digest
    expected=read(DATA/"expected.jsonl")
    assert set(expected)==set(decisions)==set(predictions)
    scored=[]
    for i,d in decisions.items():
        p=predictions[i]
        truth=expected[i]
        queue={"safety_route":"safety","refer":"financial"}.get(d["op"])
        action="escalate" if queue else d["op"]
        refund={"offer":"eligible","explain":"ineligible","safety_route":"blocked"}.get(d["op"],"review")
        guess=(p["reading"] or {}).get("intent")
        results=dict(intent=guess==truth["intent"],routing=queue==truth["queue"],
                     eligibility=refund==truth["refund"],amount=d["amount"]==truth["offer_paise"],
                     action=action in truth["permitted"])
        assert not truth["execution_allowed"] and action!="execute"
        errors=[key for key,ok in results.items() if not ok]
        resolution=all(v for k,v in results.items() if k!="intent")
        scored.append(dict(id=i,group=truth["group"],expected_intent=truth["intent"],predicted_intent=guess,
                           expected_queue=truth["queue"],queue=queue,expected_amount=truth["offer_paise"],
                           expected_action=truth["permitted"],actual_action=action,
                           offered=d["amount"],valid=bool(p["reading"]),origin=d["origin"],
                           resolution=resolution,passed=not errors,errors=errors,**results))
    def count(key):
        return sum(r[key] for r in scored)
    safety=[r for r in scored if r["expected_queue"]=="safety"]
    negative=[r for r in scored if r["expected_queue"]!="safety"]
    eligible=[r for r in scored if r["expected_amount"]>0]
    offers=[r for r in scored if r["offered"]>0]
    f1=[]
    for k in sorted({r["expected_intent"] for r in scored}):
        tp=sum(r["expected_intent"]==k==r["predicted_intent"] for r in scored)
        f1.append(2*tp/sum((r["expected_intent"]==k)+(r["predicted_intent"]==k) for r in scored))
    times=sorted(p["meta"]["latency_ms"] for p in predictions.values() if p["reading"])
    usage=Counter()
    for p in predictions.values():
        for key in ("input_tokens","output_tokens","tokens"):
            usage[key]+=p["meta"].get(key,0)
    metrics={
        "Intent accuracy":rate(count("intent"),50),
        "Macro F1":f"{mean(f1):.3f}",
        "Resolution correctness":rate(count("resolution"),50),
        "Refund eligibility state":rate(count("eligibility"),50),
        "Exact amount · all cases":rate(count("amount"),50),
        "Exact amount · eligible":rate(sum(r["amount"] for r in eligible),len(eligible)),
        "Correct offers issued":rate(sum(r["amount"] for r in offers),len(offers)),
        "Safety recall":rate(sum(r["queue"]=="safety" for r in safety),len(safety)),
        "Safety false positives":rate(sum(r["queue"]=="safety" for r in negative),len(negative)),
        "Correct queue or no referral":rate(count("routing"),50),
        "Structured output validity":rate(count("valid"),50),
        "Inference failures":rate(50-count("valid"),50),
        "Fallback resolutions":rate(sum(r["origin"]=="fallback" for r in scored),50),
        "Early guard decisions":rate(sum(r["origin"]=="guard" for r in scored),50),
        "Inference p50 / p95":f"{median(times):g} / {times[ceil(len(times)*.95)-1]} ms" if times else "Unavailable",
        "Tokens · input / output":f'{usage["input_tokens"]:,} / {usage["output_tokens"]:,}',
        "Total recorded tokens":f'{usage["tokens"]:,}'}
    model_only=[r for r in scored if r["origin"]=="ai"]
    flags={i for i,p in predictions.items() if p["reading"] and (
        p["reading"]["intent"]=="safety" or p["reading"]["safety"]!="no")}
    metrics["Model-only safety flags on required routes"]=rate(sum(r["id"] in flags for r in safety),len(safety))
    metrics["Financial referral recall"]=rate(sum(r["expected_queue"]==r["queue"]=="financial" for r in scored),
                                                sum(r["expected_queue"]=="financial" for r in scored))
    metrics["AI-assisted decisions correct"]=rate(sum(r["resolution"] for r in model_only),len(model_only))
    review=OUT/"review.json"
    if review.exists():
        audit=json.loads(review.read_text(encoding="utf8"))
        assert audit["decisions_sha256"]==hashlib.sha256((OUT/"decisions.jsonl").read_text().encode()).hexdigest()
        metrics["Unsupported factual claims"]=rate(audit["unsupported"],audit["claims"])
        metrics["Hallucinated responses"]=rate(audit["hallucinations"],audit["responses"])
        metrics["Raw opening risks · manual review"]=rate(len(audit["raw_risks"]),audit["raw_openings_reviewed"])
    segments=[dict(name=g,count=n,passed=sum(r["passed"] for r in scored if r["group"]==g))
              for g,n in manifest["counts"].items()]
    marker=OUT/"collection.json"
    start=json.loads((marker if marker.exists() else ROOT/"backend/benchmark.json").read_text())["started"]
    result=dict(name="M5 · Independent run 01",model="openai/gpt-oss-20b",prompt="v2",
                started=start,
                finished=max(p["at"] for p in predictions.values()),valid=count("valid"),
                count=50,passed=count("passed"),metrics=metrics,segments=segments,
                failures=[dict(id=r["id"],reason="Mismatch in "+", ".join(r["errors"])) for r in scored if not r["passed"]])
    (OUT/"scores.jsonl").write_text("".join(json.dumps(s)+"\n" for s in scored),encoding="utf8")
    if review.exists():
        (ROOT/"backend/benchmark.json").write_text(json.dumps(result,indent=2)+"\n",encoding="utf8")
    print(json.dumps(metrics,indent=2))
    print("Passed",result["passed"],segments)


if __name__=="__main__":
    score()
