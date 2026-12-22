"""Offline only. Never imports labels or sends a fixture ID, raw facts or a label to Groq."""
import hashlib
import json
import sys
import time
import httpx
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"backend"))
import database as db
from engine import infer,clean

DATA = ROOT/"evals/heldout/v1"
OUT = ROOT/"evals/runs/m5-v1"
UTC = timezone.utc


def collect():
    raw = (DATA/"inputs.jsonl").read_text(encoding="utf8")
    digest = hashlib.sha256(raw.encode()).hexdigest()
    assert digest == json.loads((DATA/"manifest.json").read_text())["sha256_utf8_lf"]["inputs.jsonl"]
    OUT.mkdir(parents=True,exist_ok=True)
    marker = OUT/"collection.json"
    if not marker.exists():
        if (OUT/"predictions.jsonl").exists():
            raise RuntimeError("Existing predictions are sealed. Use a new version for another evaluation.")
        token,_=db.create_session()
        w=db.subject(token)
        db.rpc("open_visitor",p_subject=w,p_role="administrator")
        # A workspace UUID is a scope, never a session credential.
        marker.write_text(json.dumps(dict(workspace=w,started=datetime.now(UTC).isoformat(),
                                         inputs=digest,model="openai/gpt-oss-20b",prompt="v2")))
    state=json.loads(marker.read_text())
    assert state["inputs"]==digest
    output=OUT/"predictions.jsonl"
    saved={json.loads(line)["id"] for line in output.read_text(encoding="utf8").splitlines()} if output.exists() else set()
    for line in raw.splitlines():
        x=json.loads(line)
        if x["id"] in saved:
            continue
        for retry in range(16):
            start=time.monotonic()
            try:
                answer,meta=infer(state["workspace"],clean(x["message"]),"unclassified",offline=True)
            except httpx.TransportError:
                # infer handles model errors. Only a failed reservation can reach here.
                # Count any ambiguous reservation against the budget and reserve afresh.
                if retry>=2:
                    raise
                time.sleep(5)
                continue
            if meta.get("reason")!="limit":
                break
            time.sleep(8)
        else:
            raise RuntimeError("Reservation unavailable. Resume later.")
        item=dict(id=x["id"],reading=answer.model_dump() if answer else None,meta=meta,
                  elapsed_ms=round(1000*(time.monotonic()-start)),at=datetime.now(UTC).isoformat())
        with output.open("a",encoding="utf8") as stream:
            stream.write(json.dumps(item,ensure_ascii=True)+"\n")
        print(x["id"],"valid" if answer else meta["reason"],flush=True)
        if meta.get("reason") in ("provider_429","provider_403","provider_401","provider_402"):
            break


if __name__=="__main__" and sys.argv[1:]==["--run"]:
    try:
        collect()
    except Exception as exc:
        print("Stopped",type(exc).__name__,getattr(exc,"status_code",None))
        sys.exit(1)
