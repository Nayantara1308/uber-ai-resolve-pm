"use client";
import { useState, useEffect, useRef } from "react";
import { Role, Space, Action, request } from "./model";
import { Icon, Badge } from "./ui";
import Rider from "./rider";
import Desk from "./desk";
const roles = [
  [
    "rider",
    "Rider",
    "Aarav Mehta · Bengaluru",
    "Review trips, inspect UPI payment evidence and resolve duplicate charges.",
  ],
  [
    "support_agent",
    "Support Agent",
    "Priya Nair · Operations",
    "Triage financial and safety queues, inspect evidence and record dispositions.",
  ],
  [
    "administrator",
    "Administrator",
    "Vikram Rao · Governance",
    "Monitor operations, product outcomes and AI evaluation.",
  ],
] as const;
export default function App() {
  const pending = useRef(false);
  const [data, set] = useState<Space>(),
    [role, choose] = useState<Role>("rider"),
    [screen, page] = useState(1),
    [selected, select] = useState(""),
    [busy, loading] = useState(false),
    [error, fail] = useState("");
  function go(n: number, ref = "") {
    select(ref);
    page(n);
    fail("");
    window.scrollTo(0, 0);
  }
  useEffect(() => {
    document.querySelector<HTMLElement>("main")?.focus({ preventScroll: true });
  }, [screen, selected]);
  const act: Action = async (op, fields = {}) => {
    if (pending.current) return false;
    pending.current = true;
    loading(true);
    fail("");
    try {
      const ticket = data?.cases.find((c) => c.ref === fields.ref);
      const result = await request(
        op,
        ticket?.revision ? { ...fields, revision: ticket.revision } : fields,
      );
      if (op === "end") {
        set(undefined);
        go(1);
        return true;
      }
      set(result);
      if (op === "report" && result.reported) go(4, result.reported);
      if (op === "enter" || op === "reset") go(result.role === "rider" ? 2 : 6);
      return true;
    } catch (e) {
      const msg =
        e instanceof TypeError || e instanceof DOMException
          ? "Connection interrupted. Refresh the case before trying again."
          : e instanceof Error
            ? e.message
            : "Try again";
      if (msg.startsWith("Session")) {
        set(undefined);
        go(1);
      }
      fail(msg);
      return false;
    } finally {
      pending.current = false;
      loading(false);
    }
  };
  const view = data && { data, go, selected, act, busy };
  return (
    <div
      className={screen <= 5 ? "phone screen-" + screen : "desk"}
      aria-busy={busy}
    >
      <div className="disclose">
        Independent portfolio prototype · Synthetic data · Simulated
        transactions {data?.preview && "· Local preview"}
      </div>
      {data && !data.preview && screen !== 1 && (
        <div className="line px-4 bg-white text-xs">
          <span>Private demo · {data.name}</span>
          <button disabled={busy} onClick={() => act("refresh")}>
            Refresh
          </button>
        </div>
      )}
      {busy && (
        <div role="status" className="progress blue">
          {screen === 1
            ? "Loading workspace…"
            : "Updating your case and checking the latest records…"}
        </div>
      )}
      {error && (
        <div role="alert" className="red p-3 line">
          {error}
          {data && !data.preview && screen !== 1 && (
            <button disabled={busy} onClick={() => act("refresh")}>
              Reload latest
            </button>
          )}
          <button onClick={() => fail("")}>Dismiss</button>
        </div>
      )}
      {screen === 1 || !view ? (
        <main
          tabIndex={-1}
          className="stack flex-1 justify-center p-4 py-6 gap-6"
        >
          <header className="flex items-center gap-3">
            <span className="grid place-items-center size-10 rounded-xl bg-black text-white">
              <Icon name="shield_with_heart" />
            </span>
            <div>
              <h1>Uber AI Resolve</h1>
              <p>Intelligent support. Verified resolutions.</p>
            </div>
          </header>
          <section className="card">
            <div>
              <div className="line">
                <h2>Select demonstration account</h2>
                <Badge tone="blue" icon="verified_user">
                  Demo
                </Badge>
              </div>
              <small>Choose a role to enter the demonstration workspace.</small>
            </div>
            <fieldset className="stack gap-3">
              <legend className="sr-only">Demonstration account role</legend>
              {roles.map(([id, title, name, desc]) => (
                <label
                  key={id}
                  className={
                    "flex items-start gap-3 p-3 border rounded-xl cursor-pointer " +
                    (role === id
                      ? "border-black ring-1 ring-black"
                      : "border-line")
                  }
                >
                  <input
                    type="radio"
                    name="role"
                    checked={role === id}
                    onChange={() => choose(id)}
                  />
                  <span>
                    <strong>{title}</strong>
                    <small className="font-semibold mb-1">{name}</small>
                    <small>{desc}</small>
                  </span>
                </label>
              ))}
            </fieldset>
            <button
              className="action"
              disabled={busy}
              onClick={() => act("enter", { role })}
            >
              Continue to demo <Icon name="arrow_forward" />
            </button>
            {data && !data.preview && (
              <button disabled={busy} onClick={() => act("reset", { role })}>
                Start fresh workspace
              </button>
            )}
            {data && !data.preview && (
              <button disabled={busy} onClick={() => act("end")}>
                End private session
              </button>
            )}
          </section>
          <aside className="stack gap-1 rounded-2xl border border-line p-4 bg-[#f1f1f1]">
            <b>Independent demonstration</b>
            <small>
              Use fictional details only. No real money is transferred. Safety
              routing is simulated and does not contact emergency services.
              Unaffiliated with Uber.
            </small>
          </aside>
        </main>
      ) : screen <= 5 ? (
        <Rider key={screen + selected} {...view} screen={screen} />
      ) : (
        <Desk key={screen + selected} {...view} screen={screen} />
      )}
    </div>
  );
}
