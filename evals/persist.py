"""Persist sealed benchmark evidence in its own retired evaluator workspace only."""
from datetime import datetime,timezone
from collect import DATA,OUT,db
import json
from uuid import uuid5,UUID
from score import read,score


def publish():
    assert (OUT/"review.json").is_file()
    score()
    state=json.loads((OUT/"collection.json").read_text())
    w=state["workspace"]
    assert w!=db.REFERENCE
    run_id=str(uuid5(UUID(w),"m5-v1"))
    where=f"workspace_id=eq.{w}&id=eq.{run_id}"
    existing=db.call("/rest/v1/evaluation_runs?select=status&"+where)
    if existing and existing[0]["status"]=="completed":
        print("Already complete")
        return
    if not existing:
        # Invalidate the evaluator personas before importing any outcomes.
        db.rpc("open_visitor",p_subject=w,p_role="rider",p_retire=True)
        db.call("/rest/v1/evaluation_runs",dict(id=run_id,workspace_id=w,run_ref="M5-v1",
            dataset_version="heldout-v1",dataset_hash=state["inputs"],provider="Groq",
            model_id=state["model"],prompt_version=state["prompt"],rules_version="v1",
            policy_versions=["DEMO-DUP-V1","DEMO-CANCEL-V1"],status="running",started_at=state["started"]))
    assert not db.call(f"/rest/v1/profiles?workspace_id=eq.{w}&is_active=eq.true&select=id")
    raw=read(OUT/"predictions.jsonl")
    rows=[]
    for k,r in read(OUT/"scores.jsonl").items():
        usage=raw[k]["meta"]
        rows.append(dict(run_id=run_id,workspace_id=w,test_ref=k,category=r["group"],
            expected_output=dict(offline_reference="heldout-v1/"+k),
            actual_output=dict(intent=r["predicted_intent"],action=r["actual_action"],queue=r["queue"],
                               amount_paise=r["offered"],origin=r["origin"]),
            classification_correct=r["intent"],resolution_correct=r["resolution"],passed=r["passed"],
            failure_reason=", ".join(r["errors"]) or None,latency_ms=usage.get("latency_ms"),
            input_tokens=usage.get("input_tokens"),output_tokens=usage.get("output_tokens")))
    query=f"/rest/v1/evaluation_results?workspace_id=eq.{w}&run_id=eq.{run_id}&select=test_ref,passed"
    if not db.call(query):
        db.call("/rest/v1/evaluation_results",rows)
    saved=db.call(query)
    assert {r["test_ref"]:r["passed"] for r in rows}=={r["test_ref"]:r["passed"] for r in saved}
    response=db.http.patch(db.URL+"/rest/v1/evaluation_runs?"+where+"&status=eq.running",
            headers={"apikey":db.config["SUPABASE_SECRET_KEY"]},
            json=dict(status="completed",completed_at=datetime.now(timezone.utc).isoformat()))
    assert response.is_success
    assert db.call("/rest/v1/evaluation_runs?select=status&"+where)==[{"status":"completed"}]
    print("Verified persisted rows",len(saved))


if __name__=="__main__":
    import sys
    if sys.argv[1:]==["--hosted"]:
        try:
            publish()
        except Exception as exc:
            import traceback
            print(type(exc).__name__,getattr(exc,"status_code",None),traceback.extract_tb(exc.__traceback__)[-1].lineno)
            sys.exit(1)
