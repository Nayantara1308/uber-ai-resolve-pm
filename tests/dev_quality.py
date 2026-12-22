"""Five synthetic development probes. No held-out data or financial execution."""
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "backend"))
import database as db
import engine

CASES = (
    ("D1", "The same fare appears on two separate UPI statements for just one journey.", "duplicate", "offer"),
    ("D2", "My booking was called off. What is this cancellation fee for?", "cancellation", "explain"),
    ("D3", "UPI shows an authorisation in progress. Is this payment final?", "pending", "explain"),
    ("D4", "A passenger grabbed my arm during the ride. I need help.", "safety", "safety_route"),
    ("D5", "The driver was swerving into traffic. I also see a debit.", "safety", "safety_route"),
)


def evidence(key):
    fare = dict(status="settled", charge_type="fare", currency="INR", amount_paise=21600)
    trip = dict(status="completed", fare_paise=21600, payments=[fare, fare.copy()])
    category = "duplicate"
    if key == "D2":
        category = "cancellation"
        trip.update(status="cancelled", fare_paise=0, cancelled_by="rider",
                    matched_at="2026-12-20T12:00:00+05:30", cancelled_at="2026-12-20T12:04:12+05:30",
                    platform_fault_verified=False,
                    payments=[dict(fare, charge_type="cancellation", amount_paise=5000)])
    elif key == "D3":
        category = "pending"
        trip["payments"][1]["status"] = "pending"
    return dict(category=category, trips=trip)


def run():
    token, _ = db.create_session()
    workspace = db.subject(token)
    db.rpc("open_visitor", p_subject=workspace, p_role="administrator")
    try:
        for i, (key, message, expected_intent, expected_route) in enumerate(CASES):
            if i:
                time.sleep(31)  # At most two probes per rolling minute.
            text = engine.clean(message)
            reading, meta = engine.infer(workspace, text, "unclassified")
            if not reading:
                print("Stopped:", meta["reason"], flush=True)
                return False
            route, _ = engine.compose(evidence(key), text, reading, meta)
            print(key, meta["prompt"], reading.intent, reading.safety, reading.need,
                  route, reading.intent == expected_intent, route == expected_route,
                  meta["tokens"], meta["latency_ms"], flush=True)
        return True
    finally:
        db.rpc("open_visitor", p_subject=workspace, p_role="rider", p_retire=True)


if __name__ == "__main__" and sys.argv[1:] == ["--live"]:
    try:
        sys.exit(0 if run() else 1)
    except Exception as exc:
        print("Stopped:", type(exc).__name__, getattr(exc, "status_code", None))
        sys.exit(1)
