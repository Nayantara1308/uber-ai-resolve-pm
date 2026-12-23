# UBER AI RESOLVE

**Delivery update.** The [hosted synthetic demonstration](https://uber-ai-resolve.vercel.app) covers five modules. The [intake release](deployment.md) adds independent trip complaints alongside guided cases. The original discovery assumptions and proposed targets follow.

[Approved decisions](decision-log.md) · [PRD v1.2](prd.md)

**AI-Powered Customer Support and Dispute Resolution**

| Attribute | Detail |
| --- | --- |
| Version | 1.0 |
| Status | Product Discovery and Definition |
| Product category | AI-Powered Customer Support |
| Industry | Mobility and Transportation |

## 1. Product Overview

Uber AI Resolve is a proposed conversational support system for riders who question a trip charge. A rider can describe the issue in their own words. The system would retrieve the relevant trip, payment records and policy, verify the charge and explain the outcome. It would automate routine decisions within defined limits and route sensitive or uncertain cases to a human specialist.

**Uber AI Resolve** uses project identifier `uber-ai-resolve-pm`. Architecture v2.0 preserves the five modules and approved Stitch screens S01–S09 for a five-minute interactive demonstration. Prefer depth in the rider journey, genuine AI and measurable outcomes over enterprise infrastructure. Use only reproducible synthetic data. No external dataset is required.

The additional spending cap is INR 0. Supabase authentication, Groq access, model compatibility and both Vercel deployments require runtime validation. No paid services, trial dependencies or automatic upgrades.

## 2. Goal

Build a functional, end-to-end product that delivers accurate, transparent and timely support while protecting financial integrity, customer trust and safety.

**Business objectives**

- Reduce support operating costs and scale support as demand grows.
- Improve customer satisfaction and reduce repeat complaints.
- Shorten average resolution time and increase successful automated resolutions.
- Maintain financial accuracy across dispute decisions and simulated refunds.

## 3. Context

Uber operates a two-sided mobility marketplace connecting riders and drivers. The way support handles disputed charges may affect rider trust, retention and operational efficiency.

**Problem hypotheses to validate**

- Riders may struggle to tell whether a payment is a duplicate or a cancellation fee is incorrect when transaction details are unclear.
- Complex support navigation and repeated requests for information may make filing a dispute difficult.
- Manual investigation of routine disputes may delay resolution, increase costs and add friction for riders.
- Riders may question decisions when support provides too little explanation.

These hypotheses require validation through discovery and user research.

## 4. Target Users

| Group | People |
| --- | --- |
| Primary users | Frequent commuters, price-sensitive riders and occasional travellers |
| Secondary users | Customer support agents and support operations managers |
| Additional stakeholders | Drivers, finance, engineering, legal and safety teams, and business leadership |

## 5. Problem Statement

How might we help riders resolve routine trip-related financial disputes accurately, transparently and efficiently while reducing support costs and protecting safety, financial integrity and trust?

## 6. Jobs To Be Done

> When I experience an unexpected charge or trip-related financial issue, I want a clear explanation and a fair resolution quickly so I can continue using the service with confidence.

## 7. Proposed Solution and Action

Combine conversational AI, structured records, deterministic business rules and human oversight. AI interprets complaints, classifies intent, summarises cases and communicates outcomes. **Only deterministic business rules may authorise refunds, calculate amounts and control simulated transaction execution.**

1. **Understand the complaint.** Accept natural language, classify intent and identify the relevant trip. Route safety concerns to human specialists as soon as they arise.
2. **Retrieve context.** Access only the rider’s authorised trip and payment records and retrieve the applicable version of the demonstration policy.
3. **Verify the dispute.** Check transactions against the policy and evaluate eligibility. Escalate complex, high-risk, sensitive or uncertain cases for human review.
4. **Resolve and explain.** Recommend an outcome based on the verified evidence. Execute only authorised simulated actions and explain the decision using the records and policy.
5. **Record the outcome.** Update case status and the audit log, collect rider feedback and record operational and AI performance metrics.

**Demonstration controls.** In India, verify distinct settled payments against the same rider, trip, obligation, currency and expected fare. Exclude holds and escalate ambiguity, partial payments and conflicts. Under synthetic DEMO-CANCEL-V1, rider cancellation through 120 seconds after matching, driver cancellation and verified platform fault waive the fee. Later rider cancellation normally costs INR 50. Use the trip-time policy and integer paise. After explicit consent, atomically simulate only the uncorrected settled excess with replay protection.

Allow at most two clarification attempts. Until calibrated, confidence cannot justify automation. Route unresolved or unsupported cases to the simulated Financial Support Queue. Safety bypasses clarification and financial processing for the simulated Priority Safety Queue. Acknowledgement targets are 24 hours and 5 minutes respectively. Never claim real emergency contact. On AI outage, preserve the case where possible and identify deterministic help or simulated review clearly.

## 8. MVP Scope

| Primary use case | Resolution task |
| --- | --- |
| Duplicate payment | Verify whether the same trip was charged twice and resolve the dispute under the applicable policy. |
| Incorrect cancellation fee | Check the trip details and fee against the applicable cancellation policy and resolve any discrepancy. |

**Required capabilities**

- User authentication, trip history and payment history.
- Conversational support, context retrieval and policy verification.
- Controlled simulated refunds and clear resolution explanations.
- Safety complaint detection and routing, with human escalation for sensitive, complex or uncertain cases.
- Case status tracking, audit logging and customer feedback.

**Outside the initial MVP**

- Additional dispute categories, advanced personalisation, enterprise management, analytics and deployment tooling.

- Real financial transactions.
- Autonomous safety incident resolution, complex fraud adjudication, driver account suspension and legal liability determination.
- Voice assistance, multilingual support and proactive dispute prediction.

## 9. Expected Product Output

Deliver one integrated web application with five modules.

| Module | Capabilities |
| --- | --- |
| A. Rider Experience | Rider dashboard, trip history, trip details, fare breakdown, payment history, AI support chat, dispute submission, resolution confirmation, case tracking and feedback |
| B. AI Resolution Engine | Intent classification, context and policy retrieval, transaction verification, risk assessment, deterministic eligibility checks, controlled execution and explanations grounded in evidence |
| C. Support Operations Dashboard | Escalated case management, investigation, complaint summaries, resolution history and human review workflows |
| D. Product Analytics Dashboard | Support request volume, resolution funnel, VARR, automated resolution rate, resolution time, customer satisfaction, escalation rate, repeat complaint rate and cost per resolution |
| E. AI Evaluation and Monitoring | Intent classification performance, resolution correctness, groundedness, hallucination rate, safety escalation performance, response latency and AI inference cost |

The approved 13-table design uses isolated workspaces with server-authorised personas. Reset only the current visitor's workspace. Eight curated scenarios cover a duplicate UPI charge, fee reversal, valid fee, pending hold, evidence conflict, safety, refund replay and rider-requested human review. Preserve S01–S09 and use DEC-013 for seed volumes.

S08 adds the five-input INR impact model from PRD §15. Show monthly and annual variable savings, including losses, separately from actual spend. S09 uses real completed runs against frozen fixtures, with no metrics before evaluation. Limit calls and tokens across interactive and offline usage.

## 10. Product Vision

Make customer support as seamless, transparent and reliable as requesting a ride.

## 11. North Star Metric

**Verified AI Resolution Rate (VARR)** measures the percentage of eligible support cases that AI-assisted automation resolves correctly without human intervention or a repeat complaint about the same issue within seven days of resolution.

**VARR = (Verified AI-resolved eligible cases ÷ All eligible support cases) × 100**

Define eligibility independently of the AI system’s resolution decision. Eligible cases remain in the denominator even if escalated or unresolved. Count a resolution as verified only after confirming correctness and observing the full seven-day follow-up period.

Use a versioned independent rubric. Retain eligible failures, abandonments, errors and referrals. Report unsupported, safety and confirmed complex fraud exclusions separately. Deduplicate by rider, trip, obligation, category and transaction evidence. Independently review ambiguous repeats and separate provisional from verified outcomes.

## 12. Proposed Success Metrics

Use a proposed 90-day production intake window. Day 90 resolutions mature on Day 97. Later resolutions need seven days of follow-up under a cutoff defined before launch. Keep unresolved eligible disputes visible. Score satisfaction as ratings of 4 or 5 out of 5 and report response rate separately. All targets and baselines are illustrative assumptions pending validation.

| Metric | Pilot target |
| --- | --- |
| Verified AI Resolution Rate | 65% |
| Support cost reduction | 30% |
| Resolution accuracy | At least 98% |
| Median automated resolution time | 2 minutes or less |
| Customer satisfaction | 85%, up from an assumed baseline of 75% |

## 13. Guardrail Metrics

These proposed limits apply alongside the pilot targets.

| Guardrail | Limit |
| --- | --- |
| Incorrect automated refund rate | At most 0.5% |
| Seven-day repeat complaint rate | At most 5% |
| Unsupported factual claim rate | At most 1% |
| Safety escalation recall | At least 99.5% |
| Unauthorised financial actions | Zero |
| Critical safety cases resolved autonomously | Zero |
| Confirmed sensitive data exposures | Zero |

## 14. Approved Technology Direction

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

## 15. Assumptions and Constraints

- **Independence.** This product enhancement proposal has no affiliation with Uber. The project has no access to proprietary Uber infrastructure or internal operational data.
- **Simulation.** Use synthetic customer, trip and transaction records exclusively. Simulate all financial actions and clearly label demonstration policies.
- **Access and oversight.** Limit AI permissions and grant only the minimum customer data access needed for each task. Escalate sensitive and uncertain cases to humans.
- **Evidence.** Treat numerical baselines, targets and financial projections as illustrative assumptions until validated. Report measured results separately from projections.
- **Architecture.** Design for maintainability, scalability and future expansion.

- **Governance.** Enforce least privilege for Rider, Support Agent and Administrator and the retention schedule in PRD §12. Minimise and redact potentially personal messages, logs and account data.
- **Evaluation.** Compare matched manual assumptions with 50 held-out synthetic cases under PRD §16. This cannot establish production confidence. Separate assumptions, targets, synthetic results, application telemetry and future production evidence. Keep hypothetical USD enterprise ROI independent of INR transactions and project expenses.

## 16. Product Development Approach

| Phase | Delivery and exit evidence |
| --- | --- |
| 1. Product discovery and requirements | Define the hypotheses, rider segments, financial and safety rules, measurable targets and traceability. |
| 2. UX/UI design | Retain the nine Stitch screens, responsive layouts, accessible controls and explicit simulation labels. |
| 3. Technical foundation | Review the migration, then test isolated identities, transactions and permissions after approval. Validate reproducible seed/reset and freeze independent evaluation cases before AI development. |
| 4. Core product and AI implementation | Prove the duplicate UPI journey first, then cancellation, safe clarification, role switching and both simulated support queues across eight scenarios. |
| 5. Analytics, evaluation and quality assurance | Reconcile S08 metrics and calculator, run the independent 50-case harness and inspect S09 failures. Test safeguards, accessibility and regressions. |
| 6. Deployment and portfolio presentation | Validate free deployment eligibility, live inference and fallback. Rehearse the five-minute walkthrough and publish genuine results, limitations and setup instructions. |
