# M4 implementation record

## Independent rider reports · release extension, 23 December 2026

Rider Home → **Report a new issue** → select an owned trip → submit fictional text.
The submitted case opens in AI Support. Use **View case status** for tracking and
feedback or **All cases** to reopen it. The original eight guided cases remain.
Switch to Support Agent for assigned escalations or Administrator → Product
Analytics → Live Demonstration Activity for the workspace's **New rider cases**
count. Refresh to see later changes. Historical metrics and the frozen evaluation
are unchanged.

The server derives the workspace and actor. The service-only `report_issue`
operation stores the case, first message and creation audit in one transaction.
An unchanged retry uses the same request UUID and returns the original reference.
A fresh form is a separate submission. If processing was interrupted after intake,
reopen the case and resume the saved turn. `assess_report` checks the revision and
uses the existing decision workflow. A new case never creates new payment evidence
or a new refund entitlement.

The project owner applied `supabase/migrations/20261223000100_rider_intake.sql`
in the hosted SQL Editor and confirmed backend-only access. [Release record](deployment.md).
Local checks
use `python -B tests/test_rider_intake.py` with mocked provider and database calls,
and `tests/rider_intake.sql` on a disposable database with all migrations and the
M3 seed. These checks provide no new model quality or hosted performance results.

## Pre-release development check · 22 December 2026

Prompt v3 keeps a restricted word list while preserving more payment terms, danger cues and negation. It gives priority to safety in mixed messages and distinguishes incomplete records from unclear intent. No changes to authorisation, escalation gates or refund logic.

Five separate synthetic probes in `tests/dev_quality.py` were run once each on v2 and v3 with genuine GPT-OSS-20B inference and neutral topic context. The engine selected the next step against local synthetic evidence. V2 classified and routed 2/5 correctly. V3 classified and routed 5/5 correctly, including both safety reports and a pending authorisation. Duplicate and cancellation outcomes stayed correct. The ten probes used 5,120 reported tokens. These examples informed development. They cannot establish independent improvement or production safety. S09 remains the original M5 prompt-v2 benchmark. No held-out rerun was performed.

This is the M4 baseline. For the latest measurements, session renewal, evaluation and isolated browser test ports see [M5 validation](m5-validation.md) and the [release checklist](deployment.md). M5 supersedes the M4 session and quota notes below.

## M4.1 · Local frontend

Next.js App Router, TypeScript, React, Tailwind and locally bundled Inter and Material Symbols implement the nine Stitch views. Rider layouts retain the 440 px frame. The 248 px operations rail reflows above the content on small screens. The screen state is in memory. Refresh returns to role selection.

The read-only FastAPI preview regenerates the M3 fixtures locally. Only selectable personas are projected. The rider sees their seven demo cases, the agent sees assigned demo referrals, and the administrator receives aggregates. The role selector in preview is a design tool and provides no authentication. Never publish the preview server or use it with customer records.

| Screens | Local walkthrough |
| --- | --- |
| S01–S03 | Choose Rider, continue, open Trips, compare ₹342 fare with ₹684 settled. |
| S04–S05 | Open support case, view the complaint and evidence, then view case status. All cases also exposes the prior-correction fixture. No fabricated receipt or AI messages. |
| S06–S07 | Switch to Support Agent. Review the Pune safety case or filter the financial queue for 84927 and inspect the private note. |
| S08 | Select Administrator, then Product Analytics. Inspect synthetic counts and vary the five calculator assumptions. |
| S09 | Open AI Evaluation. The empty state exposes suite composition only. No held-out inputs or labels are imported. |

## Run from PowerShell

The local environment already has Python 3.13, FastAPI 0.120.0 and Uvicorn 0.38.0. Run from the repository root in one terminal.

```powershell
python -B -m uvicorn backend.preview:app --host 127.0.0.1 --port 8100
```

In another terminal from the repository root, use the installed frontend dependencies. A fresh checkout requires `npm.cmd ci` in frontend first.

```powershell
Set-Location frontend
$env:RESOLVE_API = 'http://127.0.0.1:8100'
npm.cmd run dev -- --hostname 127.0.0.1
```

Open http://127.0.0.1:3000. Stop both servers before testing. From frontend with the same RESOLVE_API setting run the following.

```powershell
npm.cmd run check
npm.cmd run build
node tests/preview.mjs
```

The Edge test starts and stops its own servers on loopback ports 3100 and 8100. The Next rewrite destination is set at build time. Do not use a preview build for deployment.

## Verification · 22 December 2026

Type checking, production build, read-only browser navigation, loading, failed-request recovery, queue filters, the INR calculator and both dataset tests passed. Full accessibility and visual parity remain QA work.

## M4.2–M4.4 · Connected application

For the live demonstration use the same frontend commands above and substitute this backend command from the repository root. Run one backend at a time.

```powershell
python -B -m uvicorn backend.app:app --host 127.0.0.1 --port 8100
```

Keep SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, SUPABASE_SECRET_KEY and GROQ_API_KEY in ignored backend/.env or backend-only environment settings. The only frontend setting is RESOLVE_API. Local origins are restricted to the documented ports. In Vercel set FRONTEND_ORIGIN to the exact HTTPS frontend origin without a trailing slash.

### Guided demonstration

1. Enter as Rider. Open Trips and compare ₹342 due with ₹684 collected. Open support and check the charge. Confirm the proposed ₹342 simulation, inspect the receipt and rate the resolution.
2. From All cases, UAR-84921 demonstrates the 120-second waiver. UAR-84922 explains the valid fee. UAR-84923 explains a pending hold. UAR-84924 has missing evidence and UAR-84926 has a prior receipt.
3. Switch to Support Agent. Acknowledge UAR-84935 in the priority safety queue and record a private review. On UAR-84927 request a rule recheck. Only the rider may confirm an eligible correction.
4. Switch to Administrator. Open Product Analytics, change the INR assumptions and inspect AI Evaluation. Historical contacts, visitor actions and measured evaluation outcomes are distinct. No evaluation is triggered by a visitor.
5. Refresh retrieves current records. Start fresh workspace creates a new subject and retires previous personas. Reloading the page returns to the role chooser. The HttpOnly cookie resumes the same workspace until expiry.

### Access and decisions

- Hosted migration 20261222121224 adds open_visitor and visitor_step with execution restricted to service_role. No application tables, existing RLS policies or ledger grants were replaced. The functions reject the locked source identity. The source is read for fixture cloning and server-side aggregate calculations only.
- Anonymous sign-in was disabled. The server creates a synthetic confirmed Auth subject with random credentials at example.invalid without sending mail. It holds the access token in a same-site HttpOnly cookie for at most one hour. Production requires HTTPS. Auth verifies the subject and app metadata. Authenticated PostgREST selects current persona and permitted cases before scoped server projection. Retired users lose active persona access. No automatic refresh or physical cleanup is implemented.
- Rider input invalidates prior proposals before inference. Local safety checks take priority. Requests to override policy route to review. The model receives allowlisted support words and a topic, without trip identifiers, raw payment data, tools, credentials or evaluation answers. Groq GPT-OSS-20B supplies schema-validated classification, safety flag, clarification or review recommendation and a constrained opening. The backend supplies financial facts and policy explanations. Free text screening and redaction remain heuristic.
- DEMO-DUP-V1 and DEMO-CANCEL-V1 determine the outcome using verified evidence. The existing offer and confirmation functions calculate and recheck amounts. Confirm uses the offer ID as a stable idempotency key. The model cannot grant a refund. A deterministic response explicitly discloses inference failure. Failed database access returns an error.
- Quota reservation precedes inference with conservative limits of 10 attempts per workspace per day, 3 global requests per minute, 30 per day, 7,500 reserved tokens per minute and 100,000 per day. No inference retries or paid fallback. Provisioning is capped at 30 workspaces per rolling day. Recheck provider limits before release. The API does not read account billing status.

### Validation and limits

| Check | Evidence |
| --- | --- |
| Database | Local PGlite migration, repeated seed and visitor operations passed. Hosted migration history and service-only execution verified. |
| Hosted API | Two visitors, RLS reads, cross-user denial, private notes, disposition, recommendation, feedback, reset isolation and D01–D08 passed. Two independent clients confirmed the same offer concurrently and received a single receipt with one new ledger entry. |
| AI | Real structured Groq duplicate classification and offer passed. An initial false safety referral prompted a safety-field clarification. Cancellation and pending branches exercised the forced deterministic fallback. Six local engine tests passed. No held-out run or accuracy claim. |
| Browser | Local production Next build with live FastAPI, Supabase and Groq reached all nine views including confirmation and receipt. The final S09 run reader was added after this walkthrough. Local preview passed again after the change. A separate authenticated administrator query returned 100 historical contacts and zero evaluation runs. |
| Privacy | Git ignore and untracked checks passed. No configured values matched in frontend sources, compiled static assets or server output. Application logging suppresses provider request details. |
| Runtime | Intermittent TLS resets and slow connections occurred. The first connection took 27 seconds in one run. The local proxy timeout was extended to 85 seconds. The five-minute target and performance SLOs are unverified. |

Run `python -B tests/test_engine.py`, `python -B tests/test_data.py` and `python -B tests/check_credentials.py` after building. Use tests/visitor.sql only in a disposable seeded database. The opt-in `python -B tests/live_workflows.py --hosted` and `node tests/preview.mjs --hosted` (from frontend) consume real demo quotas and create synthetic records. The API test retires its personas. Browser and interrupted test sessions can leave synthetic records. Do not delete them without approval.

### Vercel readiness

Use separate frontend and backend project roots. The frontend built locally on Node 26.15.1 with Next.js 16.5.3. The backend runs on Python 3.13.5 using app.py and requirements.txt. These follow the [Node runtime](https://vercel.com/docs/functions/runtimes/node-js/node-js-versions), [Python runtime](https://vercel.com/docs/functions/runtimes/python) and [FastAPI conventions](https://vercel.com/docs/frameworks/backend/fastapi). Check rewrites, cookie forwarding, cold starts, quotas, abuse protection, retention and actual service limits before public access. No Vercel deployment was made. See [Groq limits](https://console.groq.com/docs/rate-limits) and [structured outputs](https://console.groq.com/docs/structured-outputs).
