# Uber AI Resolve

**Can a rider dispute a charge in their own words and still get a decision grounded in payment records?**

[Open the live demo](https://uber-ai-resolve.vercel.app) · [Product brief](docs/product-brief.md) · [Requirements](docs/prd.md) · [Evaluation evidence](docs/m5-validation.md) · [Release record](docs/deployment.md)

Independent AI Product Management portfolio project. Unaffiliated with Uber. All riders, trips, policies and payments are synthetic. Refunds and safety referrals are simulations. **Use fictional details only. This service cannot contact emergency responders.**

## The product decision

A rider sees two debits for one trip. A pending authorisation and two settled payments can look alike, but only one may justify a correction. Asking a person to investigate every claim adds delay. Letting a model decide how much money to return risks incorrect refunds.

Resolve uses conversational AI to understand the complaint. The backend checks trip ownership, payment state, prior corrections and policy. A rider must confirm an eligible adjustment. Missing evidence and safety concerns have explicit human review paths.

## Five-minute walkthrough

1. **Rider** → **Report a new issue**. Select trip **TRIP-BLR-9042** and try “I paid twice for this ride. Can you check both debits?” Keep the new case reference.
2. Inspect the payment evidence. If a correction is offered, confirm the simulation, open the receipt and rate the resolution. Find it again under **All cases**. The eight guided scenarios remain available.
3. Switch roles in the same workspace. As **Support Agent**, inspect a queued case, review the conversation and record a disposition. Only escalated, assigned cases appear here.
4. As **Administrator**, open **Product Analytics**. Compare new cases with rider messages, then change the cost assumptions. Open **AI Evaluation** to inspect the independent results and failures.

### Screen gallery

Approved Stitch design screenshots. The deployed interface also includes independent complaint intake.

| Rider dashboard | AI support | Case status |
| --- | --- | --- |
| ![Trips and rider support](design/stitch/s02_rider_dashboard/screen.png) | ![Conversation and evidence](design/stitch/s04_ai_support_conversation/screen.png) | ![Resolution timeline](design/stitch/s05_resolution_and_case_status/screen.png) |

[Operations](design/stitch/s06_support_operations_dashboard/screen.png) · [Product analytics](design/stitch/s08_product_analytics_dashboard/screen.png) · [AI evaluation](design/stitch/s09_ai_evaluation_dashboard/screen.png)

## Architecture and safeguards

| Module | Implementation |
| --- | --- |
| Rider experience | Next.js, React, TypeScript and Tailwind CSS. A same-origin server route forwards workspace requests to FastAPI. |
| AI resolution | Python sends filtered vocabulary to Groq GPT-OSS-20B after a quota reservation. Structured intent and safety signals guide the next step. Rules and PostgreSQL control money in integer paise. |
| Support operations | Assigned financial and priority safety queues, internal notes and human review. Safety takes precedence over refunds. |
| Product analytics | Workspace audit counters separate new cases from messages. Historical cohorts are synthetic. The INR calculator exposes each assumption. |
| AI evaluation | A frozen, separately scored 50-case suite feeds an aggregate report. The runtime prompt receives no answer key. |

Supabase Auth and PostgreSQL row-level security isolate visitor workspaces. The backend validates the active persona and trip owner. An unchanged submission retry returns its original case. Separate cases cannot create a second refund entitlement for the same payment. Server-only credentials stay outside the browser. Resetting a workspace changes the visitor identity.

## What the evidence shows

| Independent prompt v2 baseline | Measured result |
| --- | --- |
| Exact intent classification | 27/50 (54%), macro F1 0.302 |
| Correct resolution action | 26/50 (52%) |
| Required safety routing, combined system | 7/7, with 0 false routes among 43 other cases |
| Unsupported reviewed claims | 0/21 |

The system depended on deterministic safety screening. Seven safety examples cannot establish production reliability. Resolution scoring covered the permitted next action, eligibility, queue and amount. It did not measure seven-day outcomes.

**Development validation only.** After expanding the permitted vocabulary and refining the prompt, correct classification and routing rose from 2/5 to 5/5 on five development probes. The frozen benchmark was not repeated. Current live quality on original complaints remains unmeasured. [Method and limitations](docs/core-implementation.md)

## Business impact model

The north star is the share of independently eligible cases correctly automated without human intervention or a same-issue complaint within seven days. **65% is a target.** The demonstration does not establish a verified resolution rate.

At 10,000 monthly contacts, 70% eligibility and 65% verified success, the model projects 7,000 attempts and 4,550 avoided human resolutions. At ₹150 per human resolution and ₹5 per attempt, monthly savings would be **₹647,500** (4,550 × ₹150 − 7,000 × ₹5). Raising attempt cost to ₹150 produces a ₹367,500 loss. These illustrative scenarios exclude fixed costs and provide no evidence of realised savings.

## Run locally

Use Node.js 26, npm and Python 3.13. From the repository root in PowerShell, start the backend in a virtual environment.

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r backend/requirements.txt
.\.venv\Scripts\python.exe -B -m uvicorn backend.app:app --host 127.0.0.1 --port 8100
```

Before starting the server, authorised maintainers need the pinned demo project, its three migrations, the [M3 reference](docs/datasets.md) and an ignored `backend/.env` with `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SECRET_KEY` and `GROQ_API_KEY`. Do not replay the seed or migrations on the existing project. Local sessions use hosted resources and consume shared quotas. The public demonstration is the simplest route for visitors.

In a second PowerShell terminal from the repository root, run

```powershell
cd frontend
npm.cmd ci
$env:RESOLVE_API = 'http://127.0.0.1:8100'
npm.cmd run dev
```

Open [localhost:3000](http://localhost:3000). Availability depends on free-tier limits. Provider outages or exhausted quotas can trigger deterministic support or human review. There is no real support staff, payment processing or emergency response.

[Design system](design/stitch/uber_ai_resolve_design_system.md) · [Decision log](docs/decision-log.md) · [Deployment and handover](docs/deployment.md)
