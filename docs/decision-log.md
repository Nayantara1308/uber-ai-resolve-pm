# Uber AI Resolve | Decision log

## Release addendum · 23 December 2026

M6 retains manual Vercel Hobby deployments from separate linked directories. Automatic GitHub deployment is deferred. The owner approved independent rider complaints on existing synthetic trips alongside the eight fixtures, with the same evidence, consent, quota and safety controls. The [release record](deployment.md) supersedes earlier hosting assumptions. DEC-001 through DEC-015 remain historical decisions.

This log records approved product, business and architecture decisions. Preserve earlier entries when a later decision supersedes them. The entries below define project constraints. They do not certify service availability, pricing or completed implementation.

## DEC-001 — MVP scope and implementation strategy

**Status** Approved  
**Decision owner** Product Management

### Decision

Build a functional, integrated, end-to-end AI product with controlled implementation complexity.

Retain all five product modules while limiting unnecessary enterprise-level complexity.

### Approved product modules

#### 1. Rider experience

- User authentication
- Rider dashboard
- Trip history
- Trip details
- Payment history
- Conversational AI support
- Dispute submission
- Resolution confirmation
- Case status tracking
- Customer feedback

#### 2. AI resolution engine

- Natural language understanding
- Intent classification
- Context retrieval
- Policy retrieval
- Transaction verification
- Risk assessment
- Deterministic eligibility evaluation
- Simulated refund processing
- Grounded response generation
- Human escalation

#### 3. Support operations dashboard

- Escalated case management
- Case investigation
- Customer complaint summaries
- Resolution history
- Human review workflows
- Separate financial and safety routing subject to subsequent policy approval

#### 4. Product analytics dashboard

- Support request volume
- Resolution funnel
- Verified AI Resolution Rate
- Resolution time
- Customer satisfaction
- Escalation rate
- Repeat complaint rate
- Cost per resolution

#### 5. AI evaluation and monitoring

- Intent classification performance
- Resolution correctness
- Groundedness
- Hallucination measurement
- Safety escalation performance
- Response latency
- AI inference usage
- Evaluation reporting

### Core MVP use cases

- Duplicate payment verification and resolution.
- Incorrect cancellation fee verification and resolution.
- Mandatory safety complaint detection and simulated human escalation.
- Human review for uncertain and unsupported cases.

### Mandatory implementation requirements

- Functional frontend.
- Functional Python backend.
- Integrated relational database.
- Genuine AI model integration.
- Authentication and role-based access.
- Deterministic financial business rules.
- Synthetic data.
- Simulated financial transactions only.
- Audit logging.
- Error handling.
- Functional product analytics.
- AI performance evaluation.
- Software testing.
- Live application deployment.
- Maintainable technical documentation.

### Deferred capabilities

- Advanced personalisation.
- Voice assistance.
- Multilingual support.
- Additional financial dispute categories.
- Proactive dispute prediction.
- Advanced workforce management.
- Enterprise business intelligence.
- Production-scale monitoring infrastructure.
- Enterprise identity management.
- Advanced automated deployment infrastructure.
- Unnecessary multi-agent architectures.

### Prohibited capabilities

- Real financial transactions.
- Autonomous safety incident resolution.
- Unrestricted AI financial decisions.
- Access to proprietary Uber infrastructure.
- Use of real customer or payment data.

### Alternatives considered

- **Option A: Minimal Prototype**  
  Rejected because it provides insufficient end-to-end functionality, integration, evaluation and measurable product behaviour.
- **Option B: Functional End-to-End MVP**  
  Approved because it balances customer value, technical feasibility, implementation complexity, AI capabilities and measurable outcomes.
- **Option C: Production-Scale Enterprise System**  
  Deferred because of excessive infrastructure, operational complexity and resource requirements for the initial product release.

## DEC-002 — Zero additional cost strategy

**Status** Approved  
**Decision owner** Product Management

### Decision

The entire project must be designed, developed, tested, evaluated, maintained and deployed with zero additional financial expenditure.

**Maximum additional project budget — INR 0.**

Existing subscriptions may be used within their included usage allowances.

### Approved technology direction

- **Development Environment** — Google Antigravity IDE.
- **AI Coding Assistant** — OpenAI Codex through the existing ChatGPT subscription and included usage allowance.
- **Version Control** — Git and GitHub Free.
- **Design System** — Google Stitch or Figma Free.
- **Frontend Generation** — Vercel v0 within its free usage allowance. Use Codex for frontend implementation if free generation limits are reached.
- **Frontend** — Next.js, React, TypeScript and Tailwind CSS.
- **Backend** — Python and FastAPI.
- **Database** — Supabase PostgreSQL Free Tier.
- **Authentication** — Supabase Auth Free Tier.
- **Storage** — Supabase Storage Free Tier where required.
- **AI Inference** — Evaluate genuinely free-tier AI inference providers and locally hosted open-weight models.
  - Consider Groq Free Tier, OpenAI GPT-OSS models where available, and compatible local inference options.
  - Do not use Gemini.
  - Do not assume that ChatGPT subscription access provides free OpenAI API inference.
  - Do not finalise the AI inference provider until its availability, free limits, deployment compatibility and technical feasibility have been assessed.
- **AI Evaluation** — Python, Pytest and suitable open-source libraries.
- **Product Analytics** — Supabase, SQL, Python and free open-source visualisation libraries.
- **Frontend Deployment** — Vercel Hobby within permitted personal non-commercial usage.
- **Backend Deployment** — Evaluate compatible permanent free-tier hosting options during technical architecture planning.

### Mandatory financial constraints

- No additional paid subscriptions.
- No paid API dependencies.
- No automatic billing.
- No automatic paid upgrades.
- No dependency on temporary promotional credits.
- No services requiring payment information without explicit approval.
- No unnecessary paid infrastructure.
- No paid monitoring or analytics platforms.
- No paid domain requirement.
- No paid database upgrades.

### Free-tier engineering requirements

- Design for efficient resource consumption.
- Minimise unnecessary AI inference calls.
- Support configurable AI model providers.
- Implement rate limiting where appropriate.
- Handle exhausted free-tier quotas gracefully.
- Account for hosting and database inactivity.
- Preserve genuine AI functionality.
- Clearly distinguish AI-generated responses from deterministic fallback responses.
- Never silently replace AI functionality with hardcoded responses.
- Document free-tier limitations.
- Flag anything that could introduce expenditure before implementation.

### Financial reporting

Distinguish actual project expenditure from hypothetical enterprise business impact and ROI projections.

The zero-cost development constraint must not remove the project's financial modelling or business case analysis.

## DEC-003 — Duplicate payment eligibility

**Status** Approved · **Resolves** Q-01 · **Decision owner** Product Management

Use deterministic multi-factor verification.

### Conditions for an automated simulated refund

- The authenticated rider owns the transaction.
- Both payments belong to the same trip.
- Both relate to the same financial obligation.
- Both payments are settled.
- Capture identifiers are distinct.
- Currency and expected amounts match.
- The total settled amount exceeds the amount owed.
- No previous refund has corrected the discrepancy.
- No conflicting adjustments exist.

Refund only the verified excess amount.

Pending authorisations must not trigger refunds.

Partial payments, conflicting adjustments, ambiguous records and complex discrepancies must be escalated.

Require explicit rider confirmation.

Use atomic transactions and idempotency controls to prevent duplicate refunds.

AI cannot independently authorise financial actions.

## DEC-004 — Cancellation fee policy

**Status** Approved · **Resolves** Q-02 · **Decision owner** Product Management

Implement a deterministic, version-controlled demonstration cancellation policy.

Use India as the initial demonstration market. Use INR as the demonstration currency.

The following are synthetic demonstration rules and must never be presented as official Uber policy.

Policy version: DEMO-CANCEL-V1

- Grace period: 120 seconds after driver matching.
- Demonstration cancellation fee: INR 50.
- Rider cancellation within or exactly at the grace period qualifies for a fee reversal.
- Driver-initiated cancellation qualifies for a reversal of any rider cancellation fee.
- Verified platform-caused cancellation qualifies for a reversal.
- Rider cancellation after the grace period is chargeable unless an applicable exemption exists.
- No refund without an actual settled charge.
- Never refund more than the verified erroneous amount collected.
- Missing or contradictory evidence requires human review.

Store policy version, effective date, market, currency, applicable conditions and exemptions.

Use the policy applicable at the time of the trip.

Keep all monetary amounts in integer paise.

Document a decision table covering normal cases, exemptions, boundary conditions and failure cases.

## DEC-005 — AI confidence and clarification

**Status** Approved · **Resolves** Q-03 · **Decision owner** Product Management

Use evidence-based routing supported by evaluated AI classification confidence.

### AI responsibilities

- Intent classification
- Natural language understanding
- Clarification
- Case summarisation
- Grounded explanations

### Rules-based responsibilities

- Transaction verification
- Eligibility determination
- Refund amount calculation
- Financial authorisation
- Refund execution

Do not treat model-generated confidence as independent proof of correctness.

Require sufficient verified evidence before continuing automated financial processing.

Allow a maximum of two clarification attempts.

Escalate unresolved ambiguity after two attempts.

Safety-related complaints bypass ordinary clarification and financial resolution workflows.

Do not invent numerical confidence thresholds.

Determine calibrated thresholds through evaluation before enabling confidence-dependent automation.

Use conservative escalation until validation.

## DEC-006 — Human escalation and safety

**Status** Approved · **Resolves** Q-04 · **Decision owner** Product Management

Create two simulated operational queues.

1. Financial Support Queue
2. Priority Safety Queue

Safety-related complaints take priority.

### Required escalation fields

- Case identifier
- Authorised rider reference
- Trip reference where available
- Complaint summary
- Escalation reason
- Relevant verified evidence
- Previous actions
- Priority
- Assigned agent
- Creation and acknowledgement timestamps
- Current status

### Proposed demonstration acknowledgement targets

- Safety queue: 5 minutes.
- Financial queue: 24 hours.

These are simulated operational targets, not actual emergency service commitments.

### Case lifecycle states

- Created
- Investigating
- Awaiting clarification
- Awaiting rider confirmation
- Escalated
- Under human review
- Resolved
- Reopened
- Closed

Define valid transitions and terminal outcomes.

If escalation services fail, preserve the case when possible, implement retry handling and communicate the actual status accurately.

Never claim that a real safety specialist or emergency service has been contacted.

Clearly label all escalation functionality as a demonstration.

## DEC-007 — North Star Metric and eligibility

**Status** Approved · **Resolves** Q-05 · **Decision owner** Product Management

### North Star Metric

Verified AI Resolution Rate (VARR).

### Definition

Percentage of independently eligible support cases correctly resolved through automation without human intervention or repeat complaints concerning the same issue within seven days.

### Formula

Verified successful AI resolutions divided by all independently eligible cases, multiplied by 100.

Eligibility must be determined using a predefined, versioned rubric independent of AI decisions.

### Eligible cases retained in the denominator

- Were escalated.
- Failed automation.
- Were abandoned.
- Received incorrect resolutions.

These must not be excluded simply because automation was unsuccessful.

Exclude independently ineligible cases including unsupported dispute categories, safety complaints and confirmed complex fraud cases.

Report excluded cases separately.

### Repeat complaint matching criteria

- Rider identifier
- Trip identifier
- Financial obligation identifier
- Issue category
- Relevant transaction identifiers
- Seven-day observation window

Ambiguous repeat matches require independent review.

Separate provisional outcomes from fully verified outcomes.

Prevent denominator manipulation, double counting, premature success reporting and repeated counting of the same underlying dispute.

## DEC-008 — Pilot and measurement methodology

**Status** Approved · **Resolves** Q-06 · **Decision owner** Product Management

Use two distinct evaluation environments.

### A. Synthetic product demonstration

Use matched synthetic scenarios to compare manual support assumptions against automated resolution performance.

### Initial evaluation dataset

- 15 duplicate payment cases.
- 15 cancellation fee cases.
- 5 safety cases.
- 5 ambiguous complaints.
- 5 adversarial requests.
- 5 missing-data and failure cases.

Total: 50 initial evaluation cases.

Expand the evaluation library as the product matures.

Keep evaluation examples separate from development fixtures used to tune prompts.

### B. Proposed production pilot

- 90-day case intake window.
- Seven-day observation period after resolution.
- Cases resolved on Day 90 mature on Day 97.
- Cases resolved later require additional follow-up according to a predefined cutoff.
- Unresolved eligible cases must remain visible and must not be silently excluded.

Define the final reporting cutoff and treatment of unresolved cases before pilot launch.

### Customer satisfaction

- Use a five-point satisfaction scale.
- Ratings of 4 and 5 count as satisfied.
- Report response rate separately.

Retain all existing approved product targets.

### Keep the following measurement categories separate

1. Hypothetical business assumptions.
2. Proposed performance targets.
3. Measured synthetic evaluation results.
4. Actual application telemetry.
5. Future real-world production results.

Do not represent synthetic outcomes as actual Uber performance.

Preserve the existing enterprise ROI scenario as a separate hypothetical financial model.

Do not mix INR demonstration transactions with USD enterprise business assumptions.

The initial evaluation dataset cannot establish production-grade statistical confidence.

## DEC-009 — Data governance and permissions

**Status** Approved · **Resolves** Q-07 · **Decision owner** Product Management

Use Supabase PostgreSQL with least-privilege access and Row Level Security.

### Application roles

1. Rider
2. Support Agent
3. Administrator

Riders can access only their own authorised records.

Support agents can access only appropriately assigned or authorised cases.

Administrators manage authorised configuration, policy versions and aggregate reporting.

Prevent users from assigning themselves privileged roles.

### Records protected from direct client changes

- Refunds
- Financial eligibility
- Policies
- Audit logs
- Administrative permissions

Use synthetic trip and payment information.

Recognise that authentication information, user-entered text and logs may still contain real personal information.

Minimise data sent to external AI providers.

Remove unnecessary identifiers, credentials, payment details and sensitive information before model inference.

### Initial demonstration retention policy

- Synthetic reference fixtures: Retained for reuse.
- Raw support messages: 30 days.
- Operational case records: 90 days after closure.
- Pseudonymised audit events: 180 days.
- Anonymous aggregate analytics: Retained for longitudinal evaluation where appropriate.
- Authentication records: Retained only while required for active accounts.

These are proposed project policies, not statutory retention requirements.

Document deletion, anonymisation, access control and retention enforcement requirements.

Retain only anonymised evidence required for completed evaluation and reporting.

Never expose API keys, authentication secrets or privileged database credentials.

## DEC-010 — Technical infrastructure and budget

**Status** Approved · **Resolves** Q-08 · **Decision owner** Product Management

Maximum additional project expenditure: INR 0.

### Approved implementation stack

- **IDE** — Google Antigravity.
- **AI development assistant** — OpenAI Codex through existing ChatGPT allowance.
- **Design** — Google Stitch or Figma Free.
- **Frontend generation** — Vercel v0 within its free allowance. Use Codex when generation quotas are exhausted.
- **Frontend** — Next.js, React, TypeScript, Tailwind CSS.
- **Backend** — Python and FastAPI.
- **Database** — Supabase PostgreSQL Free Tier.
- **Authentication** — Supabase Auth Free Tier.
- **Storage** — Supabase Storage when necessary.
- **AI model integration** — Provider-independent Python inference adapter.
- **Preferred initial hosted provider** — Groq Free Tier.
- **Preferred initial model** — openai/gpt-oss-20b.

The model selection is subject to confirmation of account-specific free availability, evaluation quality and technical compatibility.

Use the OpenAI-compatible Python SDK where appropriate with the selected provider's API base URL and credentials.

Do not assume OpenAI API usage is free.

Do not use Gemini.

Do not activate paid billing.

- **Frontend deployment** — Vercel Hobby.
- **Backend deployment** — Separate Vercel FastAPI deployment from the same GitHub repository, subject to free-tier compatibility testing.
- **Analytics** — Supabase SQL, Python and Recharts.
- **Testing** — Pytest and suitable free frontend testing tools.
- **AI evaluation** — Python and open-source evaluation utilities.
- **Version control** — GitHub Free.
- **Initial workload** — Low-volume, personal, non-commercial demonstration.

Design for configurable request limits, usage monitoring and graceful quota exhaustion.

Do not introduce unnecessary vector databases, multi-agent frameworks or paid infrastructure.

Start with structured PostgreSQL policy retrieval.

### When AI inference is unavailable

- Communicate the outage accurately.
- Preserve the case where possible.
- Offer a clearly identified deterministic support workflow or human escalation.
- Never falsely present fallback responses as AI-generated responses.

No paid service, automatic billing or paid upgrade is authorised.

If a selected service becomes incompatible with the zero-cost requirement, flag the issue before changing providers.

## DEC-011 — Portfolio scope and six delivery phases

**Status** Approved · **Decision owner** Product Management

**Uber AI Resolve** uses project identifier `uber-ai-resolve-pm`. Architecture v2.0 preserves the five modules and approved Stitch screens S01–S09 for a five-minute interactive demonstration. Prefer depth in the rider journey, genuine AI and measurable outcomes over enterprise infrastructure. Use only reproducible synthetic data. No external dataset is required.

The additional spending cap is INR 0. Supabase authentication, Groq access, model compatibility and both Vercel deployments require runtime validation. No paid services, trial dependencies or automatic upgrades.

| Phase | Delivery and exit evidence |
| --- | --- |
| 1. Product discovery and requirements | Define the hypotheses, rider segments, financial and safety rules, measurable targets and traceability. |
| 2. UX/UI design | Retain the nine Stitch screens, responsive layouts, accessible controls and explicit simulation labels. |
| 3. Technical foundation | Review the migration, then test isolated identities, transactions and permissions after approval. Validate reproducible seed/reset and freeze independent evaluation cases before AI development. |
| 4. Core product and AI implementation | Prove the duplicate UPI journey first, then cancellation, safe clarification, role switching and both simulated support queues across eight scenarios. |
| 5. Analytics, evaluation and quality assurance | Reconcile S08 metrics and calculator, run the independent 50-case harness and inspect S09 failures. Test safeguards, accessibility and regressions. |
| 6. Deployment and portfolio presentation | Validate free deployment eligibility, live inference and fallback. Rehearse the five-minute walkthrough and publish genuine results, limitations and setup instructions. |

Use the PRD criteria as phase exit checks. Simulate safety timers and notifications. Preserve security and failure tests. Treat sustained availability and enterprise load as future benchmarks.

## DEC-012 — Thirteen-table relational foundation

**Status** Approved · **Decision owner** Product Management

Refine DEC-003, DEC-004, DEC-009 and DEC-010. Keep evidence, cases, receipts, independent assessments and audit history separate. Fold the obligation into trip and charge type, feedback into resolutions, and inference metadata into messages. Replace SQL policy catalogue retrieval with version-controlled demonstration configuration. Record the effective version on each decision. Backend and transaction guards must agree before executing. Use integer paise, explicit consent and one correction per disputed capture. Review partial or contradictory adjustments.

## DEC-013 — Reproducible, isolated demonstrations

**Status** Approved · **Decision owner** Product Management

Use approximately 20 riders, 200 trips, 250 transactions and 100 historical support cases. Provision eight curated scenarios separately from immutable source fixtures. One fresh Supabase Auth subject identifies each visitor workspace. Server-authorised personas share only that workspace. Reset by retiring the old workspace and provisioning another. Never reset other visitors or benchmark evidence. Keep request and token caps across resets.

## DEC-014 — Interactive INR impact model

**Status** Approved · **Decision owner** Product Management

Extend DEC-008 with the S08 INR calculator in PRD §15. Use independent eligibility as the VARR denominator and charge for all attempted cases. Keep any existing USD enterprise model separate. Distinguish hypothetical net variable savings from measured telemetry, actual spending and real-world results.

## DEC-015 — Independent evaluation and quota protection

**Status** Approved · **Decision owner** Product Management

Retain DEC-008's 50-case distribution. Freeze independent expected outcomes in version-controlled fixtures before AI implementation. Separate debugging and prompt tuning from the benchmark. Restrict evaluation execution to an authorised local runner with shared quota controls. Persist run metadata, expected and actual outcomes and failure evidence. Show only genuine measurements. Do not give visitors an unrestricted inference trigger.
