import { useState, useEffect } from "react";
import { Back, Badge, Brand, Icon, Row, label, money, when } from "./ui";
import { Trip, View } from "./model";
const route = (t: Trip) => t.pickup + " → " + t.destination;
function greeting() {
  const hour = Number(
    new Intl.DateTimeFormat("en-GB", {
      hour: "2-digit",
      hourCycle: "h23",
      timeZone: "Asia/Kolkata",
    }).format(new Date()),
  );
  return hour < 12
    ? "Good morning"
    : hour < 17
      ? "Good afternoon"
      : "Good evening";
}
function Welcome({ name }: { name: string }) {
  const [time, set] = useState(greeting);
  useEffect(() => {
    const timer = setInterval(() => set(greeting()), 60000);
    return () => clearInterval(timer);
  }, []);
  return (
    <h1>
      {time}, {name.split(" ")[0]}
    </h1>
  );
}
export function Evidence({ trip: t }: { trip: Trip }) {
  return (
    <>
      <section className="card">
        <div className="line">
          <h2>Route summary · {t.city}</h2>
          <small>
            {t.cancelled_at ? "Cancelled" : t.distance_metres / 1000 + " km"}
          </small>
        </div>
        <div className="rounded-xl bg-neutral-100 p-4">
          <div className="flex gap-3">
            <Icon name="radio_button_checked" />
            <div>
              <small>Pickup · {when(t.started_at || t.trip_at)} IST</small>
              <b>{t.pickup}</b>
            </div>
          </div>
          <div className="ml-2.5 border-l-2 border-black h-5" />
          <div className="flex gap-3">
            <Icon name="location_on" />
            <div>
              <small>
                {t.cancelled_at ? "Cancelled" : "Destination"} ·{" "}
                {when(t.completed_at || t.cancelled_at || t.trip_at)} IST
              </small>
              <b>{t.destination}</b>
            </div>
          </div>
        </div>
        <small>
          Driver · {t.driver_name} · {t.vehicle_ref}
        </small>
      </section>
      {!t.cancelled_at && (
        <section className="card">
          <h2>Fare breakdown</h2>
          {Object.entries(t.fare_components).map(([k, v]) => (
            <Row key={k} label={k === "tax" ? "GST & platform fee" : label(k)}>
              {money(v)}
            </Row>
          ))}
          <hr />
          <Row label="Original trip fare">{money(t.fare_paise)}</Row>
        </section>
      )}
      <section className="card">
        <h2>Payment timeline</h2>
        {!t.payments.length && <p>No matching payment. Request a review.</p>}
        {t.payments.map((p) => (
          <div key={p.upi_reference}>
            <div className="line">
              <Badge tone={p.status === "settled" ? "green" : "amber"}>
                {label(p.status)}
              </Badge>
              <b>{money(p.amount_paise)}</b>
            </div>
            <small>
              UPI · {p.upi_reference} · {when(p.initiated_at)}
            </small>
          </div>
        ))}
        <hr />
        <Row label="Total settled">
          {!t.payments.length
            ? "Unavailable"
            : money(
                t.payments.reduce(
                  (n, p) => n + (p.status === "settled" ? p.amount_paise : 0),
                  0,
                ),
              )}
        </Row>
      </section>
    </>
  );
}
export default function Rider({
  data,
  go,
  act,
  busy,
  selected,
  screen,
}: View & { screen: number }) {
  const [report, setReport] = useState(""),
    [trip, setTrip] = useState(""),
    [draft, write] = useState(""),
    [rating, rate] = useState(0),
    [all, expand] = useState(false);
  const c =
    data.cases.find((x) => x.ref === selected) ||
    data.cases.find((x) => x.trip === selected) ||
    data.cases[0];
  const t =
    data.trips.find((x) => x.trip_ref === selected) ||
    data.trips.find((x) => x.trip_ref === c?.trip);
  const active = data.cases.filter((x) => x.status !== "resolved");
  const nav = (
    <nav
      aria-label="Rider navigation"
      className="rider-nav fixed bottom-0 w-full bg-white border-t border-line p-2 grid grid-cols-3 z-20"
    >
      {["Home", "Trips", "Support"].map((title, i) => (
        <button
          key={title}
          aria-current={screen === 2 + i ? "page" : undefined}
          className="flex flex-col items-center text-xs gap-1 justify-center text-muted aria-[current]:text-black"
          onClick={() => go(i + 2, i === 1 ? data.trips[0]?.trip_ref : c?.ref)}
        >
          <Icon name={["home", "commute", "support_agent"][i]} />
          {title}
        </button>
      ))}
    </nav>
  );
  if (screen === 2)
    return (
      <>
        <header className="bar justify-between">
          <Brand subtitle="Rider Support" />
          <button
            aria-label="Switch demo role"
            className="w-11"
            onClick={() => go(1)}
          >
            <Icon name="swap_horiz" />
          </button>
        </header>
        <main tabIndex={-1} className="stack p-4 gap-6 pb-24">
          <div>
            <Welcome name={data.name} />
            <p>
              Review your Bengaluru trips, UPI payments or resolve an issue with
              AI.
            </p>
          </div>
          <section className="card">
            <div>
              <Badge tone="blue" icon="auto_awesome">
                AI Resolve {data.preview ? "preview" : ""}
              </Badge>
              <h2 className="mt-2">Need help with a recent fare?</h2>
            </div>
            <p>
              Check duplicate UPI debits or cancellation fees against your trip
              records.
            </p>
            <button
              className="action"
              disabled={!c}
              onClick={() => go(4, active[0]?.ref ?? c.ref)}
            >
              <Icon name="support_agent" />
              Get AI Support
            </button>
            {!data.preview && !report && (
              <button className="secondary" disabled={busy || !data.trips.length}
                onClick={() => setReport(crypto.randomUUID())}>
                Report a new issue
              </button>
            )}
            {report && (
              <form className="stack gap-3" onSubmit={async (event) => {
                event.preventDefault();
                if (trip && draft.trim() && !busy)
                  await act("report", { trip, text: draft, request_id: report });
              }}>
                <h2>Report a new issue</h2>
                <label className="stack gap-1">
                  Select your trip
                  <select required disabled={busy} value={trip}
                    className="w-full min-w-0 rounded-xl border border-line p-3"
                    onChange={(e) => { setTrip(e.target.value); setReport(crypto.randomUUID()); }}>
                    <option value="">Choose a trip</option>
                    {data.trips.map((item) => (
                      <option key={item.trip_ref} value={item.trip_ref}>
                        {item.destination} · {when(item.trip_at)} · {item.trip_ref}
                      </option>
                    ))}
                  </select>
                </label>
                <label className="stack gap-1">
                  What happened?
                  <textarea className="rounded-xl border border-line p-3" required
                    rows={4} maxLength={800} disabled={busy} value={draft}
                    onChange={(e) => { write(e.target.value); setReport(crypto.randomUUID()); }}
                    placeholder="Describe the issue in your own words" />
                </label>
                <small>Use fictional details only. Never share payment credentials. Safety review is simulated.</small>
                <button className="action" disabled={busy || !trip || !draft.trim()}>
                  Submit issue
                </button>
                <button type="button" disabled={busy}
                  onClick={() => { setReport(""); setTrip(""); write(""); }}>
                  Cancel
                </button>
              </form>
            )}
          </section>
          <section className="stack gap-3">
            <div className="line">
              <h2>
                Active support cases <Badge tone="blue">{active.length}</Badge>
              </h2>
              <button onClick={() => expand(!all)}>
                {all ? "Show less" : "All cases"}
              </button>
            </div>
            {!active.length && !all && <p>No active cases.</p>}
            {(all ? data.cases : active.slice(0, 1)).map((x) => {
              const trip = data.trips.find((y) => y.trip_ref === x.trip);
              return (
                <button
                  className="card gap-2 text-left"
                  key={x.ref}
                  onClick={() => go(x.status === "resolved" ? 5 : 4, x.ref)}
                >
                  <div className="line">
                    Case #{x.ref}
                    <Badge
                      tone={
                        x.queue === "safety"
                          ? "red"
                          : x.status === "resolved"
                            ? "green"
                            : "amber"
                      }
                    >
                      {label(x.category)}
                    </Badge>
                  </div>
                  <span>{trip && route(trip)}</span>
                  <small>
                    {label(x.status)} · {when(x.opened)}
                  </small>
                </button>
              );
            })}
          </section>
          <section className="stack gap-2">
            <h2>Recent trips</h2>
            {(all ? data.trips : data.trips.slice(0, 3)).map((y) => (
              <button
                className="card gap-1 text-left"
                key={y.trip_ref}
                onClick={() => go(3, y.trip_ref)}
              >
                <div className="line">
                  {y.service_type} · {y.destination}
                  <Icon name="chevron_right" />
                </div>
                <small>
                  {when(y.trip_at)} ·{" "}
                  {y.cancelled_at ? "Cancelled" : money(y.fare_paise)}
                </small>
              </button>
            ))}
          </section>
          <section className="card">
            <h2>Payment history</h2>
            {data.trips
              .flatMap((y) => y.payments)
              .slice(0, all ? undefined : 4)
              .map((p) => (
                <Row
                  key={p.upi_reference}
                  label={
                    "UPI · " + label(p.status) + " · " + when(p.initiated_at)
                  }
                >
                  {money(p.amount_paise)}
                </Row>
              ))}
          </section>
        </main>
        {nav}
      </>
    );
  if (!t || !c)
    return <button onClick={() => go(2)}>No trip selected · Back home</button>;
  if (screen === 3)
    return (
      <>
        <Back
          title="Trip Details & Payments"
          detail={t.trip_ref + " · " + t.service_type}
          go={() => go(2)}
        />
        <main tabIndex={-1} className="stack p-4 pb-24">
          <Evidence trip={t} />
          {c.trip === t.trip_ref ? (
            <button
              className="action"
              onClick={() => go(c.status === "resolved" ? 5 : 4, c.ref)}
            >
              Open support case
            </button>
          ) : (
            <p>No active dispute for this trip.</p>
          )}
        </main>
        {nav}
      </>
    );
  if (screen === 5)
    return (
      <>
        <Back
          title="Resolution & Case Status"
          detail={"Case #" + c.ref}
          go={() => go(2)}
        />
        <main tabIndex={-1} className="stack p-4">
          <section className="card text-center items-center">
            <Badge
              tone={c.status === "resolved" ? "green" : "amber"}
              icon={c.status === "resolved" ? "check_circle" : "schedule"}
            >
              {label(c.status)}
            </Badge>
            {c.receipt && (
              <>
                <h2>Simulated refund completed</h2>
                <b className="text-3xl">{money(c.amount || 0)}</b>
                <small>{c.receipt}</small>
              </>
            )}
            <p>{t.trip_ref}</p>
            <small>No real money is transferred.</small>
          </section>
          <section className="card">
            <h2>
              {c.status === "resolved" && !data.preview
                ? "Verified explanation"
                : "Case update"}
            </h2>
            <p>
              {c.messages.at(-1)?.sender === "Rider"
                ? "Awaiting review"
                : c.messages.at(-1)?.text}
            </p>
            <h2>Resolution timeline</h2>
            {c.messages.map((m, i) => (
              <div key={i}>
                <small>
                  {when(m.at)} · {m.sender}
                </small>
                {m.text}
              </div>
            ))}
          </section>
          {c.status === "resolved" && (
            <section className="card">
              <h2>Rate this resolution</h2>
              {c.rating ? (
                <p>Thank you · {c.rating}/5</p>
              ) : (
                <>
                  <div className="flex justify-around">
                    {[1, 2, 3, 4, 5].map((n) => (
                      <button
                        key={n}
                        className="w-11 text-2xl"
                        aria-label={n + " stars"}
                        aria-pressed={n === rating}
                        onClick={() => rate(n)}
                      >
                        {n <= rating ? "★" : "☆"}
                      </button>
                    ))}
                  </div>
                  <button
                    disabled={!rating || busy || data.preview}
                    className="action"
                    onClick={() => act("rate", { ref: c.ref, rating })}
                  >
                    Submit feedback
                  </button>
                </>
              )}
            </section>
          )}
          <button className="action" onClick={() => go(2)}>
            Back to dashboard
          </button>
        </main>
      </>
    );
  return (
    <>
      <Back title="AI Support" detail={"Case #" + c.ref} go={() => go(2)} />
      <main tabIndex={-1} className="stack p-4">
        <button
          className="card gap-1 text-left"
          onClick={() => go(3, c.ref)}
        >
          {route(t)}
          <small>
            {when(t.trip_at)} · {t.trip_ref}
          </small>
        </button>
        <div className="line">
          <Badge tone="blue">1. Payment</Badge>
          <Badge tone={c.offer ? "green" : ""}>2. Verify</Badge>
          <Badge>3. Confirm</Badge>
        </div>
        <section aria-live="polite" className="stack">
          {c.messages.map((m, i) => (
            <div
              key={i}
              className={
                m.sender === "Rider"
                  ? "rounded-2xl p-4 ml-10 bg-black text-white"
                  : "card mr-5 gap-2"
              }
            >
              {m.sender !== "Rider" && (
                <strong className="text-ai">{m.sender}</strong>
              )}
              {m.text}
            </div>
          ))}
        </section>
        {c.queue === "safety" ? (
          <div className="red p-4 rounded-xl">
            Priority safety review · No emergency services contacted.
          </div>
        ) : (
          <details className="card" open>
            <summary className="font-semibold cursor-pointer">
              Payment evidence
            </summary>
            {t.payments.map((p) => (
              <Row key={p.upi_reference} label={"UPI · " + p.status}>
                {money(p.amount_paise)}
              </Row>
            ))}
            <small>
              {t.payments.length
                ? "Check both the payment status and fare."
                : "No matching payment."}
            </small>
          </details>
        )}
        {c.offer && !c.queue && (
          <section className="card">
            <small>
              Verified payment evidence · Simulation only. No real money will
              move.
            </small>
            <Row label="Proposed simulation">{money(c.amount || 0)}</Row>
            <button
              className="action"
              disabled={busy}
              onClick={async () => {
                if (await act("confirm", { ref: c.ref, offer: c.offer! }))
                  go(5, c.ref);
              }}
            >
              Confirm simulated refund
            </button>
            <button
              disabled={busy}
              onClick={() => act("decline", { ref: c.ref })}
            >
              Decline offer
            </button>
          </section>
        )}
        <button className="secondary" onClick={() => go(5, c.ref)}>
          View case status
        </button>
        {!c.queue && c.status !== "resolved" && (
          <button
            disabled={busy || data.preview}
            onClick={() => act("human", { ref: c.ref })}
          >
            Request human review
          </button>
        )}
        {!data.preview && c.status !== "resolved" && !c.queue && !c.offer && (
          <button
            className="action"
            disabled={busy}
            onClick={() =>
              act("message", { ref: c.ref, text: c.messages[0].text })
            }
          >
            <Icon name="auto_awesome" />
            Check this charge
          </button>
        )}
        {data.preview ? (
          <p role="status">
            Read-only preview. Connect the authenticated API to chat and confirm
            refunds.
          </p>
        ) : c.status === "resolved" ? null : (
          <form
            className="composer"
            onSubmit={async (e) => {
              e.preventDefault();
              if (
                draft.trim() &&
                (await act("message", { ref: c.ref, text: draft }))
              )
                write("");
            }}
          >
            <input
              aria-label="Message"
              maxLength={800}
              placeholder="Describe the issue…"
              disabled={busy}
              value={draft}
              onChange={(e) => write(e.target.value)}
            />
            <button
              className="action"
              disabled={!draft.trim() || busy}
              aria-label="Send"
            >
              <Icon name="send" />
            </button>
          </form>
        )}
      </main>
    </>
  );
}
