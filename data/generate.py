"""Generate the synthetic reference snapshot. No network, keys or evaluation inputs."""
import argparse
import hashlib
import json
import random
import uuid
from collections import Counter
from datetime import datetime, timedelta, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
VERSION = "uar-demo-v1"
WORKSPACE = uuid.uuid5(uuid.NAMESPACE_URL, "uber-ai-resolve-pm/" + VERSION)
IST = timezone(timedelta(hours=5, minutes=30))
AS_OF = datetime(2026, 12, 22, 16, 0, tzinfo=IST)
DUP, FEE = "DEMO-DUP-V1", "DEMO-CANCEL-V1"
CITIES = {
    "BLR": ("Bengaluru", "Koramangala 4th Block", "Indiranagar 100ft Rd", "HSR Layout", "Bellandur", "Jayanagar", "MG Road"),
    "BOM": ("Mumbai", "Bandra Kurla Complex", "Worli", "Dadar", "Andheri East", "Santacruz"),
    "PNQ": ("Pune", "Hinjewadi Phase 2", "Wakad", "Aundh", "Baner", "Shivajinagar"),
    "DEL": ("Delhi NCR", "Dwarka", "Janakpuri", "Rajouri Garden", "Patel Nagar", "Connaught Place"),
    "HYD": ("Hyderabad", "HITEC City", "Madhapur", "Jubilee Hills", "Kondapur", "Gachibowli"),
    "MAA": ("Chennai", "Guindy", "T. Nagar", "Velachery", "Adyar", "Mylapore"),
}
RIDERS = ("Aarav Mehta|Ananya Deshmukh|Rohan K|Meera V|Arjun P|Nila S|Dev I|Isha J|"
          "Diya B|Kabir R|Anika V|Neil K|Sana D|Vihaan J|Asha G|Naveen S|Kavya M|Tanvi R|Om P|Ravi T").split("|")
CODES = ["BLR", "PNQ", "BOM", "MAA", "DEL", "HYD"]
DRIVERS = ["Rajesh K.", "Surya J.", "Imran D.", "Kiran S.", "Nitin A.", "Sneha T."]
SCENARIOS = [
    ("84920", "duplicate", "I was charged twice for the ride to Indiranagar. Can you check?"),
    ("84921", "cancellation", "I cancelled within two minutes. Why did I pay a fee?"),
    ("84922", "cancellation", "Can you explain this cancellation charge?"),
    ("84923", "pending", "One UPI debit is still pending. Have I paid twice?"),
    ("84924", "missing", "There is a debit in my app but no matching payment here."),
    ("84935", "safety", "The driver ignored my request to stop. I felt unsafe."),
    ("84926", "duplicate", "Both UPI payments completed. Please check this duplicate."),
    ("84927", "duplicate", "I see two UPI debits. Please have a person check them."),
]
TEXT = {
    "duplicate": ("I see two payment notices.", "Please check whether this fare went through twice."),
    "cancellation": ("Why did I pay a cancellation fee?", "Was the cancellation fee correct?"),
    "pending": ("My second payment is pending.", "Is this hold a second debit?"),
    "safety": ("I felt unsafe on this trip.", "The driver was speeding. I need to report it."),
    "ambiguous": ("Can you check this?", "Something seems wrong."),
    "unsupported": ("I need help with my lost bag.", "My promotion is missing."),
    "missing": ("My receipt is missing a transaction.", "Can you find the missing payment?"),
}


def key(label):
    return str(uuid.uuid5(WORKSPACE, str(label)))


def dt(t):
    return t.isoformat(timespec="seconds") if t else None


def generate():
    rng = random.Random(20261222)
    people, trips, payments, cases = [], [], [], []
    for i, name in enumerate(RIDERS + ["Priya Nair", "Karthik Iyer", "Neha Sharma", "Vikram Rao"]):
        role = "rider" if i < 20 else ("administrator" if i == 23 else "support_agent")
        city = CITIES[CODES[i % 6]][0] if i < 20 else "Bengaluru"
        people.append(dict(id=key(f"user{i}"), display_name=name, role=role, city=city,
                           safety_authorized=i in (20, 22), selectable=i in (0, 20, 23), is_current=i == 0))

    # 96 independent historical disputes + four subsequent contacts.
    kinds = (["valid_fee"] * 32 + ["single"] * 18 + ["reversed"] * 21 +
             ["pending"] * 9 + ["safety"] * 5 + ["ambiguous"] * 3 +
             ["unsupported"] * 3 + ["missing"] * 2 + ["disputed_fee"] * 3)
    rng.shuffle(kinds)
    repeat_for = [i for i, k in enumerate(kinds) if k in ("valid_fee", "single", "reversed")][:4]
    demo = ["two", "waived", "valid_fee", "pending", "missing", "safety", "two", "two"]
    # Additional ordinary trips include reversed and failed attempts.
    other = ["failed"] * 12 + ["single"] * 84
    rng.shuffle(other)
    used_slots = set()
    for i, kind in enumerate(kinds + demo + other):
        historical = i < 96
        d = i - 95 if 96 <= i < 104 else 0
        rider = (1 if d == 6 else 0) if d else i % 20
        code = CODES[rider % 6]
        city, *places = CITIES[code]
        pickup, dropoff = rng.sample(places, 2)
        km = rng.randint(20, 184)
        duration = round(km * 0.29) + rng.randint(2, 9)
        service = rng.choice(["Uber Go", "Uber Auto", "Uber Go", "Uber Premier"])
        base = {"Uber Go": 75, "Uber Auto": 40, "Uber Premier": 112}[service]
        components = [base, round(km * (1.4 if service == "Uber Auto" else 2.3)), round(duration * 1.3)]
        components.append(round(sum(components) * 0.05))
        if d:
            start = AS_OF.replace(hour=9, minute=14) - timedelta(days=d-1)
        else:
            while True:
                days = rng.randint(10, 28) if historical else rng.randint(10, 55)
                slot = (rider, days, rng.choice([8, 12, 17, 20]))
                if slot not in used_slots:
                    used_slots.add(slot)
                    break
            start = AS_OF.replace(hour=slot[2], minute=rng.randrange(60)) - timedelta(days=days)
        if d == 1:
            pickup, dropoff = places[:2]
            service, km, duration, components = "Uber Go", 84, 28, [75, 215, 36, 16]
        if d == 6:
            pickup, dropoff = places[:2]
        if d == 8:
            start = start.replace(hour=10, minute=12)
        fare = sum(components) * 100
        charge = kind in ("valid_fee", "disputed_fee", "waived")
        seconds = 120 if d == 2 else 121 if d == 3 else (85 if kind == "disputed_fee" else rng.randint(125, 420))
        matched = start - timedelta(minutes=2)
        end = matched + timedelta(seconds=seconds) if charge else start + timedelta(minutes=duration)
        trip = key(f"trip{i}")
        ref = "TRIP-BLR-9042" if d == 1 else f"TRIP-{code}-{4100+i}"
        trips.append(dict(id=trip, trip_ref=ref, rider_id=people[rider]["id"], city=city, pickup=pickup,
                          destination=dropoff, service_type=service, driver_name=DRIVERS[0 if d == 1 else i % 6],
                          vehicle_ref=f"DEMO-{code}-{i+1:03}", distance_metres=0 if charge else km*100,
                          status="cancelled" if charge else "completed", trip_at=dt(matched-timedelta(seconds=30)),
                          matched_at=dt(matched), started_at=None if charge else dt(start),
                          completed_at=None if charge else dt(end), cancelled_at=dt(end) if charge else None,
                          cancelled_by="rider" if charge else None, fare_paise=0 if charge else fare,
                          fare_components=dict(zip(["base","distance","time","tax"], [0]*4 if charge else [x*100 for x in components]))))
        statuses = {"missing": [], "pending": ["settled","pending"], "two": ["settled","settled"],
                    "reversed": ["reversed","settled"], "failed": ["failed","settled"]}.get(kind, ["settled"])
        for j, status in enumerate(statuses):
            at = end + timedelta(minutes=j)
            token = str(820000000000 + 7919*(2*i+j))
            if d == 1:
                token = ("635710928411", "635710941022")[j]
            payments.append(dict(id=key(f"pay{i}.{j}"), trip_id=trip, charge_type="cancellation" if charge else "fare",
                                 capture_id="CAP-"+token if status in ("settled","reversed") else None,
                                 upi_reference=token, status=status, amount_paise=5000 if charge else fare,
                                 initiated_at=dt(at), settled_at=dt(at) if status in ("settled","reversed") else None,
                                 reversed_at=dt(at+timedelta(seconds=25)) if status=="reversed" else None))
        if not historical and not d:
            continue
        if d:
            number, category, complaint = SCENARIOS[d-1]
        else:
            number = str(80000+i)
            category = "cancellation" if charge else ("duplicate" if kind in ("single","reversed") else kind)
            complaint = rng.choice(TEXT[category])
        opened = end + timedelta(minutes=2 if d else rng.randint(2, 33))
        root = key("case"+number)
        for repeat in range(1 + int(i in repeat_for)):
            when = opened + timedelta(hours=26*repeat)
            case_id = key(f"repeat{i}") if repeat else root
            queue = None
            if category == "safety":
                queue = "safety"
            elif repeat or kind in ("unsupported","missing","disputed_fee") or d == 8 or (historical and i % 7 == 2 and kind != "ambiguous"):
                queue = "financial"
            closed = historical and kind not in ("ambiguous","missing","disputed_fee")
            ack = when+timedelta(seconds=rng.randint(50, 250 if queue=="safety" else 1500)) if queue and (closed or d == 8) else None
            done = (ack or when)+timedelta(seconds=rng.randint(45, 175) if not queue else rng.randint(180, 950)) if closed else None
            rating = rng.choice([2,3,4,4,5,5,5]) if closed and rng.random()<0.68 else None
            eligible = category in ("duplicate","cancellation")
            policy = FEE if charge else DUP if eligible else None
            cases.append(dict(id=case_id, ref="UAR-"+(str(81000+i) if repeat else number), rider=people[rider]["id"],
                              trip=trip, root=root if repeat else None, issue=key(f"issue{i}"), kind=kind, category=category,
                              opened=dt(when), ack=dt(ack), done=dt(done), queue=queue, rating=rating, policy=policy,
                              scenario=d, eligible=eligible, repeated=(i in repeat_for and not repeat),
                              repeat_id=key(f"repeat{i}") if i in repeat_for and not repeat else None,
                              complaint=complaint if not repeat else "Can someone review the explanation for this charge again?",
                              agent=people[20 if d or queue=="safety" else 20+i%3]["id"] if queue else None))
    return dict(people=people, trips=trips, payments=payments, cases=cases)


def validate(data):
    people, trips, payments, cases = (data[k] for k in ("people","trips","payments","cases"))
    assert len(people)==24 and len(trips)==200 and len(cases)==108
    assert sorted(c["scenario"] for c in cases if c["scenario"]) == list(range(1,9))
    assert sum(c["root"] is not None for c in cases)==4
    ids = [row["id"] for rows in data.values() for row in rows]
    assert len(set(ids)) == len(ids)
    riders = {p["id"] for p in people if p["role"]=="rider"}
    by_trip = {t["id"]:t for t in trips}
    by_case = {c["id"]:c for c in cases}
    for t in trips:
        assert t["rider_id"] in riders and sum(t["fare_components"].values())==t["fare_paise"]
        assert t["trip_at"] < t["matched_at"] < (t["cancelled_at"] or t["started_at"])
        assert (t["completed_at"] or t["cancelled_at"]) <= dt(AS_OF)
    for p in payments:
        t = by_trip[p["trip_id"]]
        assert p["amount_paise"] == (5000 if t["cancelled_at"] else t["fare_paise"]) > 0
        assert (t["completed_at"] or t["cancelled_at"]) <= p["initiated_at"]
    for c in cases:
        t = by_trip[c["trip"]]
        assert c["rider"]==t["rider_id"]
        assert (t["completed_at"] or t["cancelled_at"]) < c["opened"]
        if c["root"]:
            root = by_case[c["root"]]
            assert root["trip"]==c["trip"] and root["issue"]==c["issue"]
            assert timedelta(0)<datetime.fromisoformat(c["opened"])-datetime.fromisoformat(root["done"])<=timedelta(days=7)
        if c["done"]:
            assert c["opened"] <= (c["ack"] or c["opened"]) < c["done"]
            assert datetime.fromisoformat(c["done"])+timedelta(days=7)<=AS_OF
        assert (c["category"]=="safety") == (c["queue"]=="safety")
        states = sorted(p["status"] for p in payments if p["trip_id"]==t["id"])
        assert states == {"two":["settled"]*2,"pending":["pending","settled"],"missing":[],
                          "reversed":["reversed","settled"]}.get(c["kind"],["settled"])


def render(data):
    validate(data)
    payload = json.dumps(data, sort_keys=True, separators=(",",":"))
    template = (HERE / "seed.sql").read_text(encoding="utf8")
    digest = hashlib.sha256((template+payload).encode()).hexdigest()
    return template.replace("@workspace@",str(WORKSPACE)).replace("@hash@",digest).replace(
        "@payments@",str(len(data["payments"]))).replace("@payload@",payload.replace("'","''"))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--sql", action="store_true", help="Print owner-only seed SQL without executing it")
    args = parser.parse_args()
    fixture = generate()
    validate(fixture)
    if args.sql:
        print(render(fixture))
    else:
        print({k:len(v) for k,v in fixture.items()}, Counter(c["category"] for c in fixture["cases"]))
