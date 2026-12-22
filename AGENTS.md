# Uber AI Resolve — Project X

## Role

Act as a senior full-stack engineer, AI engineer, technical architect and development partner.

## Project goal

Build a functional AI-powered customer support and dispute resolution application for an independent AI Product Management portfolio project.

## Business objectives

- Reduce customer support costs.
- Improve customer satisfaction.
- Reduce resolution time.
- Maintain financial accuracy and customer safety.

## MVP use cases

- Duplicate payment verification.
- Incorrect cancellation fee resolution.
- Human escalation for safety and uncertain cases.

## Technology stack

| Area | Approved direction |
| --- | --- |
| Development | Google Antigravity IDE, OpenAI Codex within existing ChatGPT allowance, Git and GitHub Free |
| Design and generation | Google Stitch or Figma Free, Vercel v0 free allowance then Codex |
| Frontend | Next.js, React, TypeScript, Tailwind CSS, Vercel Hobby |
| Backend | Python and FastAPI, separate Vercel deployment from the same repository subject to compatibility testing |
| Data | Supabase Free Tier for PostgreSQL, Auth and optional Storage. Version-controlled policy configuration and Row Level Security (RLS) |
| AI | Provider-independent Python adapter. Prefer Groq Free Tier with `openai/gpt-oss-20b` only after account, quality and compatibility checks. Where suitable, use the OpenAI-compatible SDK with provider URL and credentials. |
| Analytics and tests | Supabase SQL, Python, pandas, Recharts, pytest, free frontend testing tools and open-source AI evaluation utilities |

**INR 0 maximum additional expenditure** across development, testing, evaluation, deployment and maintenance. Low-volume personal, non-commercial demonstration only. No paid dependencies, billing, automatic upgrades, promotional-credit reliance or Gemini. Never assume free OpenAI API access. Flag any cost or incompatibility before changing providers. Avoid unnecessary vector databases and multi-agent frameworks. Monitor usage, configure request limits and account for inactive services.

## Folder responsibilities

| Folder | Responsibility |
| --- | --- |
| `docs/` | Product documentation and strategy |
| `design/` | Design system and UI references |
| `frontend/` | User interface |
| `backend/` | Python APIs and AI logic |
| `supabase/` | Database migrations and configuration |
| `data/` | Synthetic datasets |
| `evals/` | AI performance evaluations |
| `tests/` | Software testing |

## Development rules

- Inspect relevant existing files before making changes.
- Work incrementally, one requested task at a time.
- Explain technical decisions in beginner-friendly language.
- Maintain modular, reusable and readable code.
- Avoid unnecessary dependencies.
- Never expose API keys or credentials.
- Use synthetic customer and transaction data.
- Never execute real financial transactions.
- AI can classify and explain disputes.
- Deterministic business rules must authorise refunds.
- Escalate sensitive and uncertain cases.
- Clearly distinguish assumptions from measured results.
- Test implemented functionality.
- Never claim unverified functionality works.
- Obtain approval before destructive operations.

## Approved project constraints

Follow [DEC-001 through DEC-015](docs/decision-log.md) and [PRD v1.2](docs/prd.md). Preserve all five modules through live demonstration deployment, including functional product analytics and AI evaluation.

- Verify duplicate settlements by owner, trip, obligation, captures, currency, amounts and prior activity. Apply synthetic India policy DEMO-CANCEL-V1 at trip time. Use integer paise, refund only verified excess after explicit confirmation and commit atomically with idempotency.
- Require verified evidence. Calibrate confidence before relying on it. Ask at most two clarifying questions. Escalate uncertainty and unsupported cases to the simulated Financial Support Queue. Safety bypasses ordinary processing for the simulated Priority Safety Queue. Never imply real emergency contact.
- Disclose inference outages and label deterministic responses. Preserve cases where possible. Never pass off fallback as AI.
- Enforce PRD §12 retention, RLS and least privilege for Rider, Support Agent and Administrator. Protect privileged writes, redact input before inference and treat account data, messages and logs as potentially personal.
- Apply independent VARR eligibility and seven-day follow-up. Keep the 50-case evaluation set separate from tuning. Separate synthetic INR transactions, actual telemetry, proposed targets, hypothetical USD enterprise economics and future production evidence.

## Architecture v2.0

**Uber AI Resolve** uses project identifier `uber-ai-resolve-pm`. Architecture v2.0 preserves the five modules and approved Stitch screens S01–S09 for a five-minute interactive demonstration. Prefer depth in the rider journey, genuine AI and measurable outcomes over enterprise infrastructure. Use only reproducible synthetic data. No external dataset is required.

The additional spending cap is INR 0. Supabase authentication, Groq access, model compatibility and both Vercel deployments require runtime validation. No paid services, trial dependencies or automatic upgrades.

- Follow the six delivery phases in DEC-011. Preserve existing requirements, tests and the Stitch visual hierarchy.
- Use the 13 tables in PRD §12. Derive workspace from verified Auth identity. Restrict server-only persona switches to active, selectable profiles. Scope all service-role queries and never expose service credentials. Rotate the visitor workspace on reset.
- Reserve provider quota before every call and retry, including offline evaluations. Stop on unknown limits. Freeze the 50 independent cases before AI implementation and never tune on them.
- Deliver the duplicate-payment journey first. Cover all eight scenarios and S08's interactive INR model. Keep the seven-day rubric independent and never fabricate S09 metrics.
