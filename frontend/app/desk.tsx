import { useState } from "react";
import { Badge, Brand, Icon, Row, Back, label, when } from "./ui";
import { View, Stats } from "./model";
import { Evidence } from "./rider";
const rupees = (n: number) => "₹" + Math.round(n).toLocaleString("en-IN");
function Calculator() {
  const [values, set] = useState(["10000", "70", "65", "150", "5"]);
  const [volume, e, r, h, a] = values.map(Number);
  const valid =
    values.every(
      (v, i) =>
        v !== "" &&
        Number.isFinite(+v) &&
        +v >= 0 &&
        +v <= (i === 1 || i === 2 ? 100 : 1e9),
    ) && Number.isInteger(volume);
  const attempts = (volume * e) / 100,
    success = (attempts * r) / 100,
    savings = success * h - attempts * a;
  return (
    <section className="card">
      <div className="line">
        <h2>Hypothetical Financial Impact Model</h2>
        <Badge tone="amber">Illustrative assumptions</Badge>
      </div>
      <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-5">
        {[
          "Monthly cases",
          "Eligibility (%)",
          "Verified resolution (%)",
          "Human cost (₹)",
          "AI cost per attempt (₹)",
        ].map((name, i) => (
          <label key={i} className="text-xs font-semibold">
            {name}
            <input
              className="mt-2"
              type="number"
              min="0"
              max={i === 1 || i === 2 ? 100 : 1e9}
              step={i ? "any" : 1}
              value={values[i]}
              onChange={(ev) =>
                set(values.map((v, j) => (j === i ? ev.target.value : v)))
              }
            />
          </label>
        ))}
      </div>
      {valid ? (
        <div aria-live="polite" className="grid sm:grid-cols-2 gap-4">
          <div className="stack">
            <Row label="AI attempts">{attempts.toLocaleString("en-IN")}</Row>
            <Row label="Verified resolutions">
              {success.toLocaleString("en-IN")}
            </Row>
            <Row label="Human cases">
              {(volume - success).toLocaleString("en-IN")}
            </Row>
            <Row label="Baseline cost">{rupees(volume * h)}</Row>
            <Row label="Assisted cost">{rupees(volume * h - savings)}</Row>
          </div>
          <div className="stack bg-black text-white rounded-xl p-5">
            Monthly net savings
            <strong className="text-3xl">{rupees(savings)}</strong>Annual
            projection · {rupees(savings * 12)}
          </div>
        </div>
      ) : (
        <p role="alert">
          Enter nonnegative costs, whole cases and percentages from 0 to 100.
        </p>
      )}
    </section>
  );
}
const ratio = (n: number, d: number) =>
  d ? `${n}/${d} · ${((100 * n) / d).toFixed(1)}%` : "Unavailable";
function Analytics({ s: source }: { s: Stats }) {
  const [window, setWindow] = useState("30");
  const s = source.periods?.[window] ?? source;
  return (
    <>
      <div className="line">
        <h1>Product Analytics Dashboard</h1>
        <Badge tone="blue">Synthetic history · 22 Dec 2026, 16:00 IST</Badge>
        {source.periods && (
          <label className="flex items-center gap-3">
            History
            <select
              aria-label="History period"
              value={window}
              onChange={(event) => setWindow(event.target.value)}
            >
              {["30", "14", "7"].map((n) => (
                <option key={n} value={n}>
                  Last {n} days
                </option>
              ))}
            </select>
          </label>
        )}
      </div>
      {!s.contacts && (
        <p role="status">
          No historical contacts in this period. Select a wider window.
        </p>
      )}
      <div className="grid gap-4 xl:grid-cols-2">
        <section className="card">
          <h2>Verified AI Resolution Rate</h2>
          <b className="text-xl">Unavailable</b>
          <p>No measured AI resolutions. Proposed target 65%.</p>
          <Row label="Eligible disputes">{s.eligible}</Row>
          <Row label="7-day reviews · all roots">
            {s.mature} / {s.roots}
          </Row>
          <Row label="7-day repeat rate">{ratio(s.repeats, s.mature)}</Row>
          <Row label="Unresolved contacts">{s.contacts - s.completed}</Row>
        </section>
        <section className="card">
          <h2>Resolution Funnel</h2>
          <small>
            Bar widths use all contacts. Conversion uses the preceding stage.
          </small>
          {Object.entries({
            "Support contacts": s.contacts,
            "Completed contacts": s.completed,
            "Feedback received": s.ratings,
          }).map(([k, n]) => (
            <div key={k}>
              <Row label={k}>
                {k === "Support contacts"
                  ? n
                  : ratio(
                      n,
                      k === "Completed contacts" ? s.contacts : s.completed,
                    )}
              </Row>
              <div className="rounded bg-neutral-100 mt-1">
                <div
                  className="rounded h-3 bg-black"
                  style={{ width: (100 * n) / (s.contacts || 1) + "%" }}
                />
              </div>
            </div>
          ))}
        </section>
        <section className="card">
          <h2>Complaint Category Breakdown</h2>
          {Object.entries(s.categories).map(([k, n]) => (
            <Row key={k} label={label(k)}>
              {n}
            </Row>
          ))}
        </section>
        <section className="card">
          <h2>Automated vs Human-Assisted</h2>
          <Row label="Automation rate">
            {ratio(s.completed - s.human, s.completed)}
          </Row>
          {s.referrals !== undefined && (
            <Row label="Escalation rate">{ratio(s.referrals, s.contacts)}</Row>
          )}
          {s.mean_seconds != null && (
            <Row label="Mean resolution">{s.mean_seconds} s</Row>
          )}
          {s.median_auto != null && (
            <Row label="Median automated">{s.median_auto} s</Row>
          )}
          <Row label="Deterministic completions">{s.completed - s.human}</Row>
          <Row label="Human completions">{s.human}</Row>
          <Row label="Positive feedback (4–5)">
            {ratio(s.positive, s.ratings)}
          </Row>
          {s.invites !== undefined && (
            <Row label="Feedback response">{ratio(s.ratings, s.invites)}</Row>
          )}
          <hr />
          <h2>Live Demonstration Activity</h2>
          {source.live && (
            <>
              <Row label="New rider cases">{source.live.case_created || 0}</Row>
              <Row label="Rider messages">
                {(source.live.message || 0) +
                  (source.live.safety || 0) +
                  (source.live.human || 0)}
              </Row>
              <Row label="Confirmed simulations">
                {source.live.confirm || 0}
              </Row>
              <Row label="Feedback submissions">{source.live.rate || 0}</Row>
            </>
          )}
          <p>
            Current workspace only. Excludes historical fixtures and the
            pre-seeded receipt. The history filter does not change these counts.
          </p>
        </section>
      </div>
      <Calculator />
    </>
  );
}
function Evaluation({ data }: { data: View["data"] }) {
  const [index, setIndex] = useState(0);
  const report = data.benchmark;
  if (report)
    return (
      <>
        <div className="line">
          <h1>AI Evaluation Dashboard</h1>
          <Badge tone="blue">Measured · Frozen synthetic suite</Badge>
        </div>
        <section className="card">
          <div className="line">
            <h2>{report.name}</h2>
            <strong>
              {report.count} cases · {report.model} · {report.prompt}
            </strong>
          </div>
          <p>
            One offline run. Safety and intent probe every message. Resolution
            uses independent safeguards and verified evidence. No real
            transactions.
          </p>
        </section>
        <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
          {Object.entries(report.metrics).map(([name, value]) => (
            <section key={name} className="card gap-2">
              <h2 className="text-muted">{name}</h2>
              <strong className="text-xl">{value}</strong>
            </section>
          ))}
        </div>
        <div className="grid lg:grid-cols-2 gap-4">
          <section className="card">
            <h2>Pass / Fail Distribution</h2>
            <Row label="Classification and resolution both correct">
              {ratio(report.passed, report.count)}
            </Row>
            {report.segments.map((g) => (
              <div key={g.name}>
                <Row label={label(g.name)}>{ratio(g.passed, g.count)}</Row>
                <div className="rounded h-2 bg-red-100 mt-2">
                  <div
                    className="rounded h-full bg-good"
                    style={{ width: (100 * g.passed) / g.count + "%" }}
                  />
                </div>
              </div>
            ))}
          </section>
          <section className="card">
            <h2>Failure investigation · {report.failures.length}</h2>
            <p>
              Each reference links a scored output to the offline review. Answer
              keys stay offline.
            </p>
            {report.failures.map((f) => (
              <details className="border-t border-line py-2" key={f.id}>
                <summary className="cursor-pointer font-semibold">
                  {f.id} · Review
                </summary>
                <p>{f.reason}</p>
              </details>
            ))}
          </section>
        </div>
      </>
    );
  const run = data.runs?.[index];
  const rows = run?.evaluation_results || [];
  const complete =
    run?.status === "completed" && rows.length === run.expected_case_count;
  const score = (k: "classification_correct" | "resolution_correct") =>
    rows.every((r) => r[k] !== null)
      ? rows.filter((r) => r[k]).length + " / " + rows.length
      : "Unavailable";
  const metrics = complete
    ? [
        score("classification_correct"),
        score("resolution_correct"),
        "Requires safety review",
        rows.every((r) => r.latency_ms !== null)
          ? Math.round(
              rows.reduce((a, r) => a + (r.latency_ms || 0), 0) / rows.length,
            ) + " ms mean"
          : "Unavailable",
      ]
    : null;
  return (
    <>
      <h1>AI Evaluation Dashboard</h1>
      {run && (
        <section className="card">
          <select
            aria-label="Evaluation run"
            value={index}
            onChange={(e) => setIndex(Number(e.target.value))}
          >
            {data.runs?.map((r, i) => (
              <option key={r.run_ref} value={i}>
                {r.run_ref} · {r.model_id} · {r.status}
              </option>
            ))}
          </select>
          <p>
            {rows.length} / {run.expected_case_count} recorded ·{" "}
            {run.dataset_version}
          </p>
        </section>
      )}
      <p>
        Classification, groundedness, safety recall and latency across the
        frozen synthetic suite.
      </p>
      <section className="card">
        <div className="line">
          <h2>Evaluation Dataset Overview</h2>
          <Badge>50 test cases · v1</Badge>
        </div>
        <p>
          15 duplicate · 15 cancellation · 5 safety · 5 ambiguous · 5
          adversarial · 5 failure
        </p>
      </section>
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        {["Classification", "Resolution Quality", "Safety", "Performance"].map(
          (k, i) => (
            <section key={k} className="card">
              <h2>
                {i + 1}. {k}
              </h2>
              <strong>
                {metrics?.[i] ?? (run ? "Incomplete" : "Not yet evaluated")}
              </strong>
              <small>
                {
                  [
                    "Accuracy · Macro F1",
                    "Correctness · Grounding",
                    "Escalation recall",
                    "Latency · Cost",
                  ][i]
                }
              </small>
            </section>
          ),
        )}
      </div>
      <section className="card">
        <h2>Evaluation Results</h2>
        <div className="text-center py-12">
          <Icon name="fact_check" />
          <h2>
            {complete
              ? rows.filter((r) => r.passed).length +
                " of " +
                rows.length +
                " passed"
              : "No completed evaluation"}
          </h2>
          <p>
            Pass rates and failure investigations require a completed offline
            run.
          </p>
        </div>
      </section>
    </>
  );
}
export default function Desk({
  data,
  screen,
  selected,
  go,
  act,
  busy,
}: View & { screen: number }) {
  const [filter, change] = useState(""),
    [search, find] = useState(""),
    [note, write] = useState("");
  const admin = data.role === "administrator",
    c = data.cases.find((x) => x.ref === selected),
    t = data.trips.find((x) => x.trip_ref === c?.trip);
  const rows = data.cases.filter(
    (x) =>
      (!filter || x.queue === filter) &&
      [x.ref, x.rider, x.category, x.status]
        .join(" ")
        .toLowerCase()
        .includes(search.toLowerCase()),
  );
  if (screen === 7 && c && t && !admin)
    return (
      <>
        <Back
          title={"Case #" + c.ref}
          detail={c.rider + " · " + t.city + " · " + label(c.status)}
          go={() => go(6)}
        />
        <main
          tabIndex={-1}
          className="grid gap-4 p-4 lg:grid-cols-[1fr_1.4fr_1fr] items-start"
        >
          <div className="stack">
            <section className="card">
              <h2>Case & Customer Details</h2>
              <Row label="Customer">{c.rider}</Row>
              <Row label="Category">{label(c.category)}</Row>
              <Row label="Agent">{data.name}</Row>
              <Row label="Queue">{c.queue}</Row>
              <Row label="Opened">{when(c.opened)}</Row>
            </section>
            <section className="card">
              <h2>Case Activity Timeline</h2>
              {c.messages.map((m, i) => (
                <Row key={i} label={when(m.at)}>
                  {m.sender}
                </Row>
              ))}
            </section>
          </div>
          <div className="stack">
            <section className="card">
              <h2>Complaint summary</h2>
              <p>{c.summary || c.messages[0]?.text}</p>
              <Badge tone="blue">Case record</Badge>
            </section>
            <section className="card">
              <h2>Complete Conversation History</h2>
              {c.messages.map((m, i) => (
                <div className="p-3 rounded-xl bg-neutral-100" key={i}>
                  <small>
                    {m.sender} · {when(m.at)}
                  </small>
                  {m.text}
                </div>
              ))}
            </section>
            <section className="card">
              <h2>Internal Agent Notes</h2>
              <p>{c.note || "No private notes yet."}</p>
              <textarea
                aria-label="Private review note"
                placeholder="Add review evidence"
                value={note}
                disabled={data.preview}
                onChange={(e) => write(e.target.value)}
              />
              <h2>Human Review & Disposition</h2>
              <p>
                {c.queue === "safety"
                  ? "Priority safety review. No emergency services contacted."
                  : "Financial actions require independent checks and rider consent."}
              </p>
              {c.queue ? (
                ["acknowledge", "note", "recommend", "disposition"].map(
                  (op) => (
                    <button
                      key={op}
                      disabled={
                        data.preview ||
                        busy ||
                        (!note.trim() && op !== "acknowledge") ||
                        (op === "recommend" &&
                          (c.queue === "safety" ||
                            !["duplicate", "cancellation"].includes(
                              c.category,
                            )))
                      }
                      className="secondary"
                      onClick={() => act(op, { ref: c.ref, note })}
                    >
                      {op === "disposition"
                        ? "Complete human review without payment"
                        : op === "recommend"
                          ? "Recommend rule review"
                          : op === "note"
                            ? "Save private note"
                            : "Acknowledge"}
                    </button>
                  ),
                )
              ) : (
                <p>Review completed. No open referral.</p>
              )}
            </section>
          </div>
          <div className="stack">
            {c.queue === "safety" ? (
              <div className="card red">
                Safety escalation · Financial review blocked
              </div>
            ) : (
              <>
                <Evidence trip={t} />
                <section className="card">
                  <h2>Applicable Demonstration Policy</h2>
                  {t.cancelled_at
                    ? "DEMO-CANCEL-V1 · 120 seconds inclusive"
                    : "DEMO-DUP-V1 · Verify distinct settled captures and prior corrections."}
                </section>
              </>
            )}
          </div>
        </main>
      </>
    );
  return (
    <div className="lg:flex min-h-dvh">
      <aside className="lg:w-[248px] shrink-0 bg-white border-r border-line p-4 stack lg:gap-8">
        <Brand
          subtitle={admin ? "Analytics & Governance" : "Support Operations"}
        />
        <nav className="flex flex-wrap lg:flex-col gap-1">
          {(admin
            ? ["Support Operations", "Product Analytics", "AI Evaluation"]
            : ["Overview", "Financial Queue", "Safety Queue"]
          ).map((k, i) => (
            <button
              key={k}
              className={
                "flex items-center gap-2 px-3 " +
                ((
                  admin
                    ? screen === [6, 8, 9][i]
                    : filter === ["", "financial", "safety"][i]
                )
                  ? "bg-black text-white hover:bg-neutral-800"
                  : "")
              }
              onClick={() =>
                admin
                  ? go([6, 8, 9][i])
                  : change(["", "financial", "safety"][i])
              }
            >
              <Icon
                name={
                  (admin
                    ? ["support_agent", "monitoring", "fact_check"]
                    : [
                        "dashboard",
                        "account_balance_wallet",
                        "health_and_safety",
                      ])[i]
                }
              />
              {k}
            </button>
          ))}
        </nav>
        <div className="lg:mt-auto">
          <b>{data.name}</b>
          <button className="secondary w-full mt-2" onClick={() => go(1)}>
            <Icon name="swap_horiz" />
            Switch Demo Role
          </button>
        </div>
      </aside>
      <main tabIndex={-1} className="flex-1 stack p-4 lg:p-6 gap-6">
        {screen === 9 && admin ? (
          <Evaluation data={data} />
        ) : screen === 8 && data.stats ? (
          <Analytics s={data.stats} />
        ) : (
          <>
            <h1>Support Operations Dashboard</h1>
            <p>
              Monitor financial disputes and priority safety escalations. All
              notifications are simulated.
            </p>
            {admin ? (
              <section className="card">
                <h2>Historical operations · aggregate access</h2>
                <Row label="Contacts">{data.stats?.contacts}</Row>
                <Row label="Completed">{data.stats?.completed}</Row>
                <button className="action" onClick={() => go(8)}>
                  View product analytics
                </button>
              </section>
            ) : (
              <>
                <div className="grid sm:grid-cols-3 gap-4">
                  {["", "financial", "safety"].map((q) => (
                    <button
                      key={q}
                      onClick={() => change(q)}
                      className="card text-left"
                    >
                      {q ? label(q) + " queue" : "Assigned cases"}
                      <strong className="text-2xl">
                        {data.cases.filter((x) => !q || x.queue === q).length}
                      </strong>
                    </button>
                  ))}
                </div>
                <section className="card border-red-200">
                  <h2 className="text-danger">
                    <Icon name="health_and_safety" /> Priority Safety Queue
                  </h2>
                  {data.cases
                    .filter((x) => x.queue === "safety")
                    .map((x) => (
                      <button
                        className="line red p-3"
                        key={x.ref}
                        onClick={() => go(7, x.ref)}
                      >
                        {x.ref} · {x.rider}
                        <span>Review →</span>
                      </button>
                    ))}
                </section>
                <section className="card">
                  <h2>Case Management Queue</h2>
                  <input
                    type="search"
                    placeholder="Search cases, riders or categories"
                    aria-label="Search cases"
                    value={search}
                    onChange={(e) => find(e.target.value)}
                  />
                  <div className="overflow-auto">
                    <table className="w-full">
                      <thead>
                        <tr>
                          {[
                            "Case ID",
                            "Rider",
                            "Issue",
                            "Status",
                            "Opened",
                            "Action",
                          ].map((v) => (
                            <th key={v}>{v}</th>
                          ))}
                        </tr>
                      </thead>
                      <tbody>
                        {rows.map((x) => (
                          <tr key={x.ref}>
                            <td>{x.ref}</td>
                            <td>{x.rider}</td>
                            <td>{label(x.category)}</td>
                            <td>
                              <Badge
                                tone={x.queue === "safety" ? "red" : "amber"}
                              >
                                {label(x.status)}
                              </Badge>
                            </td>
                            <td>{when(x.opened)}</td>
                            <td>
                              <button
                                className="secondary"
                                onClick={() => go(7, x.ref)}
                              >
                                Investigate
                              </button>
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                  {!rows.length && <p>No cases match this filter.</p>}
                </section>
              </>
            )}
          </>
        )}
      </main>
    </div>
  );
}
