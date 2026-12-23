# Uber AI Resolve | Product Requirements Document

**Release addendum.** Alongside the guided cases, authenticated riders can submit original issues for owned trips, track independent references and receive support. Retries reuse the submission key. Assigned escalations enter operations. Live case counts exclude guided fixtures and follow-up messages. See [implementation](core-implementation.md) and [release record](deployment.md). The numbered v1.2 baseline follows.

## 1. Document Information

| Field | Value |
| --- | --- |
| Product | Uber AI Resolve — Project X |
| Document version | 1.2 |
| Product status | Product Discovery and Definition |
| Category | AI-powered customer support in mobility and transportation |
| Internal stakeholders | Product, design, engineering, data science, AI/ML, QA, support operations, finance, safety, legal and leadership |
| Sources | [Product brief v1.0](product-brief.md), [decision log](decision-log.md) and [project instructions](../AGENTS.md) |

This independent proposal has no affiliation with Uber. Customer scenarios, trips and payments are synthetic. Only demonstration policies and simulated financial actions are permitted. Approved rules define intended behaviour. Performance targets and baselines remain unverified.

### Architecture v2.0 · DEC-011 through DEC-015

| Phase | Delivery and exit evidence |
| --- | --- |
| 1. Product discovery and requirements | Define the hypotheses, rider segments, financial and safety rules, measurable targets and traceability. |
| 2. UX/UI design | Retain the nine Stitch screens, responsive layouts, accessible controls and explicit simulation labels. |
| 3. Technical foundation | Review the migration, then test isolated identities, transactions and permissions after approval. Validate reproducible seed/reset and freeze independent evaluation cases before AI development. |
| 4. Core product and AI implementation | Prove the duplicate UPI journey first, then cancellation, safe clarification, role switching and both simulated support queues across eight scenarios. |
| 5. Analytics, evaluation and quality assurance | Reconcile S08 metrics and calculator, run the independent 50-case harness and inspect S09 failures. Test safeguards, accessibility and regressions. |
| 6. Deployment and portfolio presentation | Validate free deployment eligibility, live inference and fallback. Rehearse the five-minute walkthrough and publish genuine results, limitations and setup instructions. |

## 2. Executive Summary

A rider who sees two payment entries needs to know whether money was collected twice. Asking the rider to reconstruct the trip can add friction and manual investigation cost. The MVP connects conversational support to authorised trip and payment evidence for duplicate charges and disputed cancellation fees. Riders receive an explanation, a confirmed simulated adjustment where eligible, or a tracked handoff. The pilot will test whether this reduces cost, delays and repeat contacts while protecting accuracy, trust and safety.

## 3. Problem Definition

- **User problem.** Riders may struggle to distinguish holds from charges, understand a fee or follow a dispute to closure.
- **Business problem.** Repeated investigations may consume agent capacity and increase cost as request volume grows.
- **Root cause hypotheses.** Fragmented records may cause repeated questions. Unclear transaction labels and unexplained policy decisions may lead to repeat complaints.
- **Opportunity.** Reuse verified context to resolve routine cases and give specialists the evidence needed for exceptions.

Before scope sign-off, design should observe riders completing synthetic dispute tasks and record comprehension, repeated steps and abandonment. Operations should compare manual and assisted handling of matched scenarios. Finance and safety should independently label expected outcomes. Product should revise the hypotheses if participants understand existing labels or assisted handling adds effort. Synthetic tests cannot establish real dispute prevalence or savings.

## 4. Target Users and Segmentation

Behavioural segments are hypotheses and may overlap.

| Users | Behaviour and pain point | Job to be done |
| --- | --- | --- |
| Frequent commuters | Compare many similar trips and struggle to match charges | Find the right ride quickly and verify each payment |
| Price-sensitive riders | Scrutinise unexpected charges and uncertain refund amounts | Understand the exact disputed amount before confirming |
| Occasional travellers | Need guidance through unfamiliar support paths | Describe the issue once and track what happens next |
| Support agents | Investigate exceptions with incomplete context | Review evidence and resolve or route the case safely |
| Operations managers | Monitor queues and repeat work | Identify where automation fails and measure its cost |

**Rider job.** When a charge surprises me, I want a fair resolution and a clear explanation quickly so I can keep riding with confidence.

## 5. Product Objectives

**Vision.** Make customer support as seamless, transparent and reliable as requesting a ride.

**North Star.** Verified AI Resolution Rate (VARR) measures correct automated resolution without human intervention or a same-issue repeat within seven days. Section 15 defines the denominator.

| Business objective | Customer objective | Proposed key results for the proposed 90-day intake cohort |
| --- | --- | --- |
| B1 Scale successful automation and reduce operating cost | Resolve routine issues without repeated exchanges | VARR 65%, support cost reduction 30% |
| B2 Reduce resolution time and repeat complaints, improve satisfaction | Get a timely, understandable answer | Median automated resolution within 2 minutes, satisfaction from an assumed 75% to 85%, track average time |
| B3 Maintain financial accuracy, trust and safety | Receive a fair outcome or specialist review | Resolution accuracy at least 98% and all guardrails below |

| Proposed guardrail | Limit |
| --- | --- |
| Incorrect automated refund rate | ≤ 0.5% |
| Seven-day repeat complaint rate | ≤ 5% |
| Unsupported factual claims | ≤ 1% |
| Safety escalation recall | ≥ 99.5% |
| Unauthorised financial actions | Zero |
| Critical safety cases resolved autonomously | Zero |
| Confirmed sensitive data exposures | Zero |

## 6. MVP Scope

| MoSCoW | Release boundary |
| --- | --- |
| Must Have | All 22 FRs across Rider Experience, AI Resolution Engine, Support Operations Dashboard, Product Analytics Dashboard and AI Evaluation and Monitoring. Deliver a live integrated demonstration with genuine inference, tested controls and maintained documentation. |
| Should Have | Refine trip selection and wording using usability evidence after core delivery. |
| Could Have | Optional dashboard filters within existing allowances. |
| Won't Have | No additional disputes, advanced personalisation, voice, multilingual support, prediction, enterprise BI, identity or workforce management, production-scale monitoring, advanced deployment automation or unnecessary multi-agent systems in MVP. Exclude complex fraud adjudication, driver suspension and legal determinations. |

Real financial actions, autonomous safety resolution, unrestricted AI financial decisions, proprietary Uber systems and real customer or payment data are prohibited. Should and Could items are illustrative enhancements outside the 22 release requirements.

Preserve the visual hierarchy, responsive layouts and accessible controls of Stitch S01–S09. Reconcile sample data with real synthetic records. S07 agents recommend outcomes and never authorise payments. S08 uses the 65% target. S09 displays only actual evaluated models and measured outcomes.

## 7. User Journeys

All handoffs are labelled simulations. Every flow checks access before retrieving private records. A safety signal at any turn supersedes the current workflow. Refunds below always mean simulations.

| Journey and entry | Rider action | System checks and decision | Outcome and alternate path |
| --- | --- | --- | --- |
| Duplicate settlement · payment history | Select trip, report two charges, review evidence and confirm | Compare distinct settled captures with fare and refund history, recheck on confirmation | Record one excess charge refund and show receipt. Decline leaves balances unchanged. Unclear matches go to review. |
| Incorrect fee · cancelled trip | Dispute fee and review the proposed correction | Compare settled fee with policy and cancellation evidence | Confirm to simulate the excess refund. Changed evidence invalidates the offer and triggers reassessment. |
| Valid fee · fare details | Ask why a fee applies | Verify fee and explain the applicable condition and amount | Close with no refund if accepted. A challenge opens human review. |
| Pending authorisation · payment details | Report a second entry | Distinguish a hold from a settlement and explain current status | No refund or release-date promise. If status changes, recheck on return. Disputed status goes to an agent. |
| Missing transaction · trip support | Identify trip and report missing charge | Retry authorised lookup and request a record selection if available | Resume verification on a match. Otherwise hand off with missing evidence flagged. |
| Ambiguous complaint · chat | Describe unclear issue and answer a focused question | Check safety first, ask which trip or charge and reassess | Continue if clear. Ambiguity after two attempts or refusal routes to review. |
| Safety complaint · any support turn | Report a threat, even alongside a fee dispute | Stop automation, invalidate offers and route to safety queue | Show tracked handoff after acknowledgement. On failure retain urgent pending status and alert operations. |
| Human escalation · case view | Request review and later reopen case status | Queue evidence and summary, agent accepts, investigates and records decision | Show outcome or request missing information. Any refund returns through eligibility and rider confirmation. |
| Feedback · resolved case | Rate resolution or skip | Validate owner and case state, save rating once | Thank rider or leave unrated. Failed submission can retry without changing resolution. |

## 8. Functional Requirements

| ID | Feature | Description | Priority | Expected behaviour | Dependencies |
| --- | --- | --- | --- | --- | --- |
| FR-001 | Access | Enforce authenticated workspace, authorised persona, reset and ownership on every request | Must | Reject expired or foreign access before retrieval | Supabase Auth, role grants |
| FR-002 | Rider dashboard | Show trips, support and active cases | Must | Link each item to its detail or show an empty state | FR-001 |
| FR-003 | Trip history | List owned trips with date and status | Must | Open the selected trip without switching context | FR-001, trips |
| FR-004 | Trip and payment details | Display fare components, fees and linked payments | Must | Distinguish pending, settled and refunded amounts by currency | FR-003, payments |
| FR-005 | Support chat | Create or resume a case and persist messages | Must | Preserve trip context and deduplicate retries by message ID | FR-001, cases |
| FR-006 | Intent | Classify messages and clarify ambiguity | Must | Ask at most twice, then refer unresolved cases | FR-005, model |
| FR-007 | Safety routing | Screen every incoming turn before routine action | Must | Freeze financial processing and route safety signals to the simulated Priority Safety Queue | FR-005, safety queue |
| FR-008 | Context | Retrieve the minimum authorised transaction evidence | Must | Bind case, trip and rider and flag gaps | FR-001, FR-004 |
| FR-009 | Policy lookup | Select the applicable version by event time and issue | Must | Record a unique policy reference or block the decision | Versioned Git configuration, FR-008 |
| FR-010 | Duplicate verification | Reconcile captures with the fare obligation | Must | Separate genuine excess from holds and repeated rows | FR-008, FR-009 |
| FR-011 | Fee verification | Compare settled fee to policy entitlement | Must | Return the verified difference or a reason for review | FR-008, FR-009 |
| FR-012 | Eligibility | Apply backend rules to verified evidence | Must | Produce a reason, amount and evidence version or block | FR-007, FR-010 or FR-011 |
| FR-013 | Confirmation | Show proposed amount, currency and simulation label | Must | Bind explicit rider consent to current offer | FR-012 |
| FR-014 | Simulation | Revalidate and atomically record the adjustment and outcome | Must | Return one receipt per entitlement across cases and retries | FR-013, refund ledger, audit store |
| FR-015 | Explanation | Explain evidence, policy, status and next step | Must | Use verified facts and distinguish offers from completed simulations | Decision record, templates |
| FR-016 | Escalation | Accept rider requests and automatic referrals | Must | Persist reason, summary, evidence links and queue acknowledgement | FR-005, routing service |
| FR-017 | Case tracking | Display persisted status and resolution history | Must | Reflect server transitions after reload | Cases, resolutions |
| FR-018 | Agent dashboard | List authorised referrals and enable investigation and disposition | Must | Show summary, records and history, enforce assignment and rules | FR-016, role grants |
| FR-019 | Product analytics | Aggregate funnel, volume, automation, time, satisfaction, escalation, repeats and cost | Must | Display VARR, cohort, denominator and maturity plus the interactive INR scenario model | Section 15 events |
| FR-020 | Feedback | Accept optional ratings on resolved cases | Must | Store one response per resolution and allow skipping | FR-017, feedback store |
| FR-021 | Audit | Append actor, action, evidence references and result | Must | Trace decisions and deny unaudited financial writes | Protected audit store |
| FR-022 | AI monitoring | Track quality, latency, quotas and inference cost by release and frozen run | Must | Join labelled outcomes to model and prompt versions | Evaluation fixtures, telemetry |

## 9. User Stories and Acceptance Criteria

### US-001 · Access (FR-001)

As a rider, I want private access, so that only my records appear.

- **AC-001** Given a valid session, When I open my account, Then only my trips appear.
- **AC-002** Given a foreign case ID or expired session, When I request details, Then access is denied without record data.
- **AC-045** Given a Rider session, When the client requests Administrator privileges, Then role and grants remain unchanged.
- **AC-046** Given an unauthorised Support Agent, When a foreign case is queried directly, Then RLS returns no private records.
- **AC-047** Given a client session, When refund, eligibility, policy, audit or permission writes are attempted, Then each direct write fails.
- **AC-074** Given two visitors, When one requests a foreign trip, payment or case, Then no data or write access is granted.
- **AC-075** Given a forged role or profile, When a switch is requested, Then the server denies unauthorised selection.
- **AC-076** Given two workspaces, When one visitor resets, Then only their scenarios restart and prior offers are inaccessible without resetting global quotas.

### US-002 · Rider dashboard (FR-002)

As a rider, I want a support entry point, so that I can resume a dispute.

- **AC-003** Given an open case, When I select it, Then its current status opens.
- **AC-004** Given no trips, When I sign in, Then an empty state and support link appear.

### US-003 · Trip history (FR-003)

As a commuter, I want dated trip history, so that I find the right ride.

- **AC-005** Given two similar trips, When I select one, Then its ID matches the detail view.
- **AC-006** Given a stale trip link, When I follow it, Then no substitute trip is selected.

### US-004 · Trip and payment details (FR-004)

As a rider, I want payment status labels, so that I can recognise a hold.

- **AC-007** Given a hold and settlement, When I open details, Then each has its own status and amount.
- **AC-008** Given missing payment data, When I open details, Then the amount is marked unavailable, never zero.

### US-005 · Support chat (FR-005)

As a rider, I want conversational support, so that I describe the issue once.

- **AC-009** Given a selected trip, When I send a complaint, Then the case contains my message and trip.
- **AC-010** Given a lost acknowledgement, When I resend the same message, Then only one copy exists.
- **AC-048** Given a provider outage with successful safety screening, When a rider submits a message, Then the saved case shows the outage and offers labelled deterministic help or simulated review.

### US-006 · Intent (FR-006)

As a rider, I want a focused follow-up, so that my complaint is understood.

- **AC-011** Given an unclear charge, When I send it, Then chat asks which charge.
- **AC-012** Given one unsuccessful clarification, When the second answer is unclear, Then review starts without an offer.
- **AC-049** Given one failed clarification with no risk, When another question is needed, Then a second attempt is allowed and no third prompt can be sent.

### US-007 · Safety routing (FR-007)

As a rider, I want specialist handling, so that a threat receives attention.

- **AC-013** Given an active offer, When I report danger and a fee, Then the offer is blocked and safety routing starts.
- **AC-014** Given a queue outage, When a threat arrives, Then urgent work persists and operations is alerted without claiming delivery.
- **AC-050** Given a threat with an ambiguous payment, When screening runs, Then no clarification or financial action occurs and the simulated Priority Safety Queue receives the referral.
- **AC-051** Given failed safety screening, When a rider confirms an offer, Then no commit occurs and priority triage starts.

### US-008 · Context (FR-008)

As a rider, I want evidence from my trip, so that the decision uses relevant records.

- **AC-015** Given a selected trip, When verification starts, Then only its linked records are loaded.
- **AC-016** Given missing records, When retry fails, Then review opens without an inferred charge.
- **AC-052** Given a record containing credentials and unrelated identifiers, When the inference payload is inspected, Then neither appears in the payload.

### US-009 · Policy lookup (FR-009)

As an agent, I want versioned evidence, so that I can reproduce a decision.

- **AC-017** Given a superseded rule, When an older trip is evaluated, Then its effective rule is cited.
- **AC-018** Given overlapping versions, When lookup runs, Then automation stops for review.

### US-010 · Duplicate verification (FR-010)

As a rider, I want duplicate verification, so that I avoid paying twice.

- **AC-019** Given two qualifying settlements, When checks run, Then the extra capture is identified.
- **AC-020** Given one settlement plus a hold, When checks run, Then no refundable duplicate is reported.
- **AC-053** Given one capture listed twice, When duplicates are checked, Then no excess is inferred from repeated rows.
- **AC-054** Given distinct captures against different obligations, When a duplicate is alleged, Then no duplicate offer is produced.
- **AC-055** Given a partial payment or conflicting adjustment, When reconciliation runs, Then financial review starts without an offer.
- **AC-056** Given only pending authorisations, When a refund is requested, Then no refund or promised release date appears.

### US-011 · Fee verification (FR-011)

As a rider, I want a fee check, so that I understand the charge.

- **AC-021** Given a settled fee above entitlement, When checks run, Then only the excess is identified.
- **AC-022** Given a matching fee, When checks run, Then the decision explains why no refund applies.
- **AC-057** Given a settled 5000 paise fee and rider cancellation at 119 or 120 seconds, When DEMO-CANCEL-V1 applies, Then the proposed reversal is 5000 paise in both tests.
- **AC-058** Given a rider cancellation at 121 seconds without exemption, When the settled fee is 5000 paise, Then no reversal is offered.
- **AC-059** Given driver cancellation or verified platform fault, When a settled 3000 paise fee is checked, Then the offer is exactly 3000 paise.
- **AC-060** Given a missing required timestamp or contradictory actor, When fee verification runs, Then the case is referred without an offer.
- **AC-061** Given an exempt cancellation without a settled charge, When the rule runs, Then no refund is issued.

### US-012 · Eligibility (FR-012)

As a finance reviewer, I want bounded offers, so that overpayment is prevented.

- **AC-023** Given a verified excess, When rules run, Then the offer equals the unrefunded excess.
- **AC-024** Given a full prior refund, When rules run, Then no new offer is issued.
- **AC-062** Given a 6000 paise settled fee with 5000 owed, When eligibility is checked, Then only 1000 paise is offered.

### US-013 · Confirmation (FR-013)

As a rider, I want control over confirmation, so that I can decline a correction.

- **AC-025** Given a current offer, When I confirm, Then consent records the exact offer version.
- **AC-026** Given a declined or changed offer, When execution is requested, Then no refund is written.

### US-014 · Simulation (FR-014)

As a rider, I want one reliable receipt, so that retries cannot duplicate a refund.

- **AC-027** Given a confirmed offer, When commit succeeds, Then one simulated receipt matches the amount.
- **AC-028** Given concurrent confirmations, When both execute, Then one ledger entry exists and retries return its status.
- **AC-063** Given an existing receipt on another case for the same fully corrected capture, When confirmation is replayed, Then no second adjustment is created.
- **AC-064** Given a ledger failure during commit, When execution aborts, Then no partial outcome or success receipt remains.

### US-015 · Explanation (FR-015)

As a rider, I want a clear explanation, so that I can assess fairness.

- **AC-029** Given a verified fee, When I view the decision, Then the amount and applicable rule appear.
- **AC-030** Given an invented model amount, When output is checked, Then a verified template replaces it.

### US-016 · Escalation (FR-016)

As a rider, I want human review, so that I can challenge an outcome.

- **AC-031** Given a disputed decision, When I request help, Then a tracked referral appears.
- **AC-032** Given no queue acknowledgement, When delivery retries, Then the case remains Escalated with one pending referral.
- **AC-065** Given failed delivery followed by recovery, When the referral retries, Then one simulated queue item is acknowledged with the actual timestamp.

### US-017 · Case tracking (FR-017)

As a rider, I want case progress, so that I know what remains.

- **AC-033** Given an acknowledged and assigned referral, When I refresh, Then human review appears.
- **AC-034** Given a status fetch error, When I refresh, Then the UI indicates unavailable status without closing the case.
- **AC-066** Given a resolved dispute, When the rider challenges the same issue, Then Reopened retains the original issue key.

### US-018 · Agent dashboard (FR-018)

As an agent, I want an investigation queue, so that I resolve exceptions efficiently.

- **AC-035** Given an assigned case, When I save a reasoned disposition, Then history and rider status update.
- **AC-036** Given an unassigned and unauthorised restricted case, When I request evidence, Then access is denied and logged.

### US-019 · Product analytics (FR-019)

As an operations manager, I want a reliable funnel, so that I can measure scale.

- **AC-037** Given a known fixture, When I filter the pilot, Then counts reconcile with cases.
- **AC-038** Given an immature cohort, When I view VARR, Then immature successes remain provisional and eligible cases remain in the denominator.
- **AC-067** Given an eligible escalation, abandonment, failed automation and incorrect resolution on four distinct cases, When VARR is calculated, Then all four remain in the denominator with zero successes.
- **AC-068** Given a verified same-issue repeat on day six, When contacts are reconciled, Then one eligible dispute and zero verified successes remain.
- **AC-069** Given an otherwise successful Day 90 resolution, When reporting runs on Days 96 and 97 at the resolution time, Then the first result is provisional and the second qualifies only after full follow-up.
- **AC-070** Given a Day 92 resolution, When Day 97 reporting runs, Then the outcome remains provisional until Day 99 at the earliest.
- **AC-071** Given ambiguous repeat identifiers, When matching runs, Then independent review is required before success credit.
- **AC-077** Given 10,000 cases, 70% eligibility, 65% VARR, INR 150 human cost and INR 5 per attempt, When the scenario updates, Then 4,550 verified resolutions, 5,450 human cases and INR 647,500 monthly savings appear.
- **AC-078** Given zero volume or costs above baseline, When inputs change, Then no division by zero occurs and negative savings remain visible.

### US-020 · Feedback (FR-020)

As a rider, I want optional feedback, so that I can rate the outcome.

- **AC-039** Given a resolved case, When I submit a rating, Then one linked response is saved.
- **AC-040** Given a repeated submission, When I retry, Then the count remains one.
- **AC-072** Given five invitations with ratings 3, 4 and 5, When feedback is summarised, Then satisfaction is two thirds and response rate is 60%.
- **AC-079** Given a retry after submission, When coverage is calculated, Then only one invitation and rating count for that resolution.

### US-021 · Audit (FR-021)

As a finance reviewer, I want a decision history, so that I can reconcile adjustments.

- **AC-041** Given a completed refund, When I inspect the trail, Then consent, rule and receipt are linked.
- **AC-042** Given audit persistence failure, When commit runs, Then the financial write rolls back.

### US-022 · AI monitoring (FR-022)

As an AI evaluator, I want release comparisons, so that I can detect regressions.

- **AC-043** Given labelled cases, When evaluation runs, Then versioned quality and cost metrics appear.
- **AC-044** Given missing labels, When reporting runs, Then unknown outcomes are flagged and never counted as correct.
- **AC-073** Given exhausted free quota, When a new inference request arrives, Then no paid call occurs and telemetry distinguishes fallback from model output.
- **AC-080** Given a draft, running or failed run, When S09 loads, Then actual status appears without invented completed metrics.
- **AC-081** Given a completed frozen run, When a failure is selected, Then expected and actual outputs and the recorded reason are traceable to the fixture.
- **AC-082** Given a shared request or token limit, When a retry or reset occurs, Then inference stops at the cap and fallback is identified.

## 10. Business Rules

**Approved synthetic rules for India only (DEC-003 and DEC-004).** These are not official Uber policies. Store all monetary values as integer paise and use INR for demonstration transactions.

| Rule | Decision |
| --- | --- |
| Precedence | Safety overrides every flow, including confirmation. Then check ownership, evidence completeness, effective policy and prior actions. Unresolved conflicts block automation. |
| Settlement | Only a posted, settled capture counts. Pending holds, failed or reversed entries cannot be refunded. Explain a hold without promising a release date. Count repeated capture IDs once. |
| Duplicate | Require exactly two distinct settled captures for the same rider, trip, fare obligation and currency, each equal to the full verified fare, with one fare owed. Treat the later capture as excess. Route split fares, ties, more captures or unclear links to review. |
| Cancellation | Require a cancelled trip, verified event time, cancelling party, applicable policy inputs and a linked settled fee. The versioned demonstration schedule determines the fee owed, including zero for an exempt event. A matching fee stands. Missing inputs or undercharges require review, never extra collection. |
| Amount | Use integer minor units in the original currency. Excess equals the duplicate capture or the positive difference between collected and owed fee. Subtract completed adjustments for the same obligation, floor at zero and cap at the remaining settled balance. Never convert currencies. |
| Prior activity | Search across all cases. Show the prior receipt if fully covered. Deduct only reconciled prior credits from verified excess. Escalate partial payments and ambiguous adjustments. Block and reconcile pending, conflicting or excessive adjustments. |
| Confirmation | Require affirmative consent to the exact simulated amount and currency. Decline cancels the offer. Changed evidence or policy invalidates consent and requires a new decision. |
| Execution | Lock the entitlement by rider, trip, obligation and disputed capture. Recheck safety, consent and remaining excess within the commit. Atomically save receipt, case outcome and audit. Return the existing result on replay. No payment provider connection. |
| Human review | Route contested, uncertain, sensitive, unsupported or suspected fraud cases to authorised staff. Explain scope and track the referral. Staff cannot bypass financial controls or adjudicate excluded disputes. Safety requires specialist review and cannot auto-close. |

### DEMO-CANCEL-V1 decision table

Select the unique policy effective at trip time. Store version, effective date, market, currency, conditions and exemptions. Apply safety and ownership gates first. Missing or contradictory evidence overrides automation. For verified settled fees, the maximum reversal is the positive collected excess over the fee owed, less any prior correction.

| Verified scenario | Fee owed (paise) | Action |
| --- | ---: | --- |
| Missing match time where required, negative interval, conflicting actor, unclear policy or currency | Unknown | Human review, no automated offer |
| No settled fee, including a pending hold | — | No refund |
| Driver cancels or verified platform fault | 0 | Reverse the uncorrected rider fee |
| Rider cancels before 120 seconds after matching | 0 | Reverse verified fee |
| Rider cancels exactly at 120 seconds | 0 | Same exemption |
| Rider cancels after 120 seconds with verified applicable exemption | 0 | Reverse verified fee |
| Rider cancels after 120 seconds without exemption | 5,000 | Explain valid INR 50 fee, reverse only verified overcollection, refer undercharges without collection |

### Simulated escalation and case lifecycle

Label all handoffs as demonstrations. The Priority Safety Queue takes precedence over the Financial Support Queue. Proposed acknowledgement targets from creation are 5 minutes and 24 hours respectively. Never imply real specialist or emergency contact. Persist case ID, authorised rider reference, optional trip, summary, reason, verified evidence, previous actions, priority, queue, assigned agent, creation and acknowledgement times and current status. Leave assignment and acknowledgement unset until observed. Retry failed delivery against one referral and disclose actual status.

| State | Allowed next states and conditions |
| --- | --- |
| Created | Investigating after intake, or Escalated on risk |
| Investigating | Awaiting clarification, Awaiting rider confirmation, Escalated or Resolved on verified decision |
| Awaiting clarification | Investigating on reply, or Escalated on refusal, exhausted attempts or risk |
| Awaiting rider confirmation | Investigating on evidence change, Resolved on receipt, Closed on recorded decline or Escalated on uncertainty |
| Escalated | Under human review after acknowledgement and assignment. Delivery failures remain Escalated with a pending delivery flag. |
| Under human review | Investigating for verified routine rechecks, Awaiting clarification within limits, Awaiting rider confirmation for rule-approved offers, or Resolved by authorised disposition |
| Resolved | Reopened on challenge, or Closed after recorded outcome |
| Reopened | Investigating or Escalated with the original issue key |
| Closed | Terminal. Link later contacts to the same underlying issue without another success. |

Any active safety signal freezes financial actions and routes to priority review, including during human handling. Safety disposition requires a human. Terminal reasons include simulated refund, verified no-refund explanation, human disposition and declined offer. A decline, referral or abandonment alone never counts as successful resolution.

## 11. AI Product Requirements

| Responsibility | Contract |
| --- | --- |
| AI | Interpret language, classify, extract candidate references, summarise for agents, request clarification and phrase verified explanations. |
| Backend | Authenticate, enforce scope, evaluate safety signals, resolve references, retrieve policies, verify records, determine eligibility and amounts, require consent, execute simulations and persist outcomes. |
| Humans | Investigate uncertainty, review evidence and own safety dispositions. Correct labels through recorded review. |

**Structured output.** Require intent (duplicate, cancellation fee, pending authorisation, missing transaction, safety, ambiguous or unsupported), independent safety flag (yes, no, uncertain), confidence from 0 to 1, candidate trip reference or null, missing fields, evidence IDs, clarification or null and summary. Reject unknown fields, invalid types and references outside supplied context. Never accept financial instructions, eligibility or amount fields from the model.

- Screen every turn for safety independently of primary intent. A positive signal from either screening path overrides routine classification. Uncertain safety or failed screening blocks routine processing and routes for specialist triage.
- Supply only scoped records and the unique demonstration policy effective at the event. Treat user messages and retrieved text as untrusted data. Ignore embedded instructions to change access, reveal secrets or call tools. Give the model no write credentials.
- Use evaluated classification confidence only alongside verified evidence. Before calibration, escalate conservatively and disable confidence-dependent automation. Ask at most two focused questions per dispute, then refer unresolved ambiguity. Safety bypasses clarification. Never request credentials or full payment details.
- Use labelled deterministic support or simulated review if inference fails or quotas run out. Disclose the outage, preserve the case when possible and never label fallback as AI. Failed safety screening requires priority triage.
- Validate factual statements against referenced evidence. Render amounts and outcomes from server fields. On invalid output, timeout or unsupported claims, use a clearly labelled verified template if screening succeeded, otherwise transfer with available context. Never imply an action succeeded without a receipt.
- Record model, prompt, policy and rule versions with timing, token use, validation failures, overrides and evaluation labels. Review trends by intent and release using section 16.

## 12. Data Requirements

All entities use stable IDs and timestamps. Enforce ownership and role checks at service and database boundaries. Assigned staff see only necessary records. Safety content is restricted to specialists. Analytics receives pseudonymous events only.

| Entity | Essential attributes and links | Purpose and access |
| --- | --- | --- |
| Users | Auth subject, role, account status | Identity and permissions. Self-read, controlled role administration |
| Trips | Rider ID, status, times, fare, currency, cancellation facts | Rider history and verification. Owner and authorised staff read |
| Payments | Trip, obligation and capture IDs, type, status, amount, currency, settlement time | Reconciliation. Service writes, owner sees masked details |
| Support cases | Rider, optional trip, issue key, intent, status, risk, owner, opened and closed times | Workflow. Rider sees own public state, assigned staff investigate |
| Messages | Case, sender, message key, synthetic text, safety flag | Conversation. Participants only, restrict internal annotations |
| Policies | Issue, version, effective interval, conditions, fee schedule, demo label | Reproducible decisions. Controlled publishing, service reads |
| Resolutions | Case, evidence IDs, policy and rule versions, reason, mode, offer version, consent, amount, outcome | Decision history. Backend writes, owner sees explanation |
| Simulated refunds | Resolution, capture, entitlement key, amount, currency, state, receipt | Prevent duplicate actions. Backend writes, rider reads own receipt |
| Escalations | Case, reason, queue, assignee, summary, acknowledgement, disposition | Human routing. Authorised queue staff only |
| Feedback | Resolution, rider, rating | Satisfaction. Owner submits, analysts see aggregates |
| Analytics events | Event ID, pseudonymous keys, time, type, approved properties | Funnel analysis. Service emits, analysts read scoped data |
| Audit logs | Actor, case, action, evidence version, result, correlation ID | Accountability. Append-only service access, restricted reviewers read |

### Permissions and retention (DEC-009)

Enforce Supabase PostgreSQL Row Level Security and server checks. Rider reads only owned authorised records. Support Agent access requires assignment or explicit authorisation, including safety clearance when needed. Administrator manages approved configuration, policy versions and aggregate reporting. Finance and evaluation personas use scoped authorised views, without additional application roles. Block self-promotion and direct client changes to refunds, eligibility, policies, audit logs or permissions.

Treat authentication, messages and logs as potentially personal. Strip unnecessary identifiers, secrets, payment details and sensitive content before external inference. Never expose API keys or privileged credentials.

| Record | Initial demonstration retention |
| --- | --- |
| Synthetic reference fixtures | Retain for reuse |
| Raw support messages | 30 days from creation |
| Operational cases and linked details | 90 days after closure |
| Pseudonymised audit events | 180 days from creation |
| Anonymous aggregate analytics | Retain where useful for longitudinal evaluation |
| Authentication | Only while required for active accounts |

These are proposed project policies, not statutory periods. Schedule expiry checks, delete expired records and derived copies or irreversibly anonymise permitted aggregates. Remove account access on deactivation. Restrict purge operations to authorised services, record counts without payloads and test expiry and failed-job retries. Keep only necessary anonymised evidence for completed reporting and evaluation.

### Physical model and access boundaries

Use one fresh Supabase Auth subject per visitor workspace. The backend validates the session and derives the subject for every privileged request. It can switch only among active, selectable personas belonging to this workspace. Retire the old subject on reset and provision a fresh copy. Never reuse visitor credentials or reset other visitors, benchmark evidence or global quotas.

- **Identity and evidence** — `profiles`, `trips`, `payments`. Scope references by workspace. Trip and charge type define the obligation. A disputed capture identifies one correction across all cases. Escalate complex discrepancies.
- **Workflow** — `support_cases`, `messages`, `resolutions`, `simulated_refunds`, `escalations`. Messages include visibility and sanitised AI metadata. Resolutions store ratings and invitation times. Derive simulated acknowledgement deadlines from referral creation.
- **Measurement** — `analytics_events`, `case_assessments`, `audit_logs`. Use the latest independent assessment per underlying dispute, checking linked contacts and reopens before crediting a success after 168 hours.
- **Benchmark** — `evaluation_runs`, `evaluation_results`. Store the dataset hash, expected and actual outputs, failure diagnostics and measured usage. Keep independent JSONL and manifest in Git.
- **Policy** — Retrieve version-controlled configuration at trip time and recheck the effective version on confirmation. Initial financial guards accept DEMO-DUP-V1 and DEMO-CANCEL-V1. Require parity tests against the SQL guard before changing either policy.

Generate approximately 20 synthetic riders, 200 trips, 250 payments and 100 historical cases without external data. Keep eight interactive scenarios distinct from historical and evaluation data. D01–D08 cover duplicate UPI, waived fee, valid fee, pending hold, missing or conflicting evidence, safety, refund replay and requested human review.

## 13. Non-Functional Requirements

Record NFR-001, NFR-003 and NFR-004 as future performance benchmarks. Security, privacy, financial integrity and functional safeguards remain demonstration release gates.

| ID | Area | Acceptance test |
| --- | --- | --- |
| NFR-001 | Performance | At 25 concurrent sessions, p95 trip detail load ≤ 2 seconds and p95 chat response ≤ 8 seconds from send to rendered reply. |
| NFR-002 | Reliability | Replay 100 concurrent confirmations for one offer. Require one receipt and no partial commits, including injected storage failures. |
| NFR-003 | Availability | Successful authenticated case read probes ≥ 99.5% of scheduled minute probes per pilot month. |
| NFR-004 | Scalability | Double load to 50 sessions for 15 minutes with fewer than 1% failed requests and no lost accepted cases. |
| NFR-005 | Security | Deny every unauthorised operation in the role matrix. No exposed secrets or live payment endpoints in release scans. |
| NFR-006 | Privacy | Zero raw messages, direct identifiers or payment credentials in sampled telemetry and export fixtures. |
| NFR-007 | Accessibility | Meet WCAG 2.2 AA on core flows. Verify keyboard completion, focus, screen reader status announcements and contrast manually and with automated checks. |
| NFR-008 | Maintainability | Every rule change has a version, owner and passing boundary tests. Policy fixtures can change without editing prompts. |
| NFR-009 | Observability | Trace every simulated adjustment and handoff by correlation ID. Simulate a visible alert within 1 minute of failed safety delivery in controlled fault tests. Do not claim continuous monitoring or emergency contact. |
| NFR-010 | Cost efficiency | Account for every model call including retries. Warn before configured free limits, rate-limit requests and stop before paid usage. Test zero billable calls and labelled fallback at exhaustion. |

## 14. Edge Cases and Error Handling

| Scenario | Expected behaviour | Fallback | Escalation | Severity |
| --- | --- | --- | --- | --- |
| Currency mismatch or split payment | Block calculation | Preserve evidence | Finance review | High |
| Prior adjustment in progress | Suppress offer | Reconcile ledger | Agent if unresolved | High |
| Timeout after commit | Avoid second execution | Look up receipt by entitlement | Finance if inconsistent | High |
| Consent stale or withdrawn | Reject execution | Recompute or discard | On challenge | High |
| Missing policy or record | Withhold decision | Retry scoped lookup | Agent if gap remains | High |
| Mixed safety and payment intent | Freeze offer | Durable specialist referral | Immediate safety | Critical |
| Inference quota exhausted | Disclose interruption and stop calls | Save case if possible, offer labelled rule-based support | Priority triage if screening unavailable | High |
| Model unavailable or malformed | Block model action | Verified template or human intake | Safety if unscreened | High |
| Prompt asks for another rider’s data | Deny access | Safe response and audit | Security on suspected exposure | Critical |
| Queue unavailable | Keep pending status | Retry durable referral and alert | Immediate for safety | Critical |
| Database unavailable | Never report success | Show failure and available simulated support route if reachable | Operations immediately, safety for risk | Critical |
| Session expires during chat | Hide private context | Reauthenticate and revalidate | Security if access persists | High |
| Rider abandons clarification | Keep Awaiting clarification | Resume from saved state | If risk or requested | Medium |
| Feedback submission fails | Preserve decision | Retry with same key | Operations if persistent | Low |

## 15. Product Analytics and Event Tracking

Require event ID, UTC time, environment, release, pseudonymous session key and, once created, opaque case and issue keys. Deduplicate by event ID. Use server records for decisions and financial outcomes. Exclude free text, names, precise locations, raw trip identifiers and payment details.

| Event | Trigger | Additional required properties | Purpose | KPI |
| --- | --- | --- | --- | --- |
| support_opened | Support entry visible | Entry surface | Count starts | Start volume |
| case_created | First complaint saved | Entry surface, cohort | Count demand | Request volume |
| intent_assessed | Screening completed | Intent, safety route, version | Measure routing | Intent mix |
| clarification_requested | Question shown | Reason, turn | Locate friction | Clarification rate |
| evidence_checked | Lookup completes | Completeness, policy version or missing flag | Detect gaps | Verification rate |
| eligibility_labelled | Independent rubric applied | Eligible flag, reason, rubric version | Fix denominator | Eligible volume |
| decision_recorded | Rules return | Reason code, rule version, mode | Inspect outcomes | Decision rate |
| offer_viewed | Simulation shown | Offer key, version | Measure reach | Offer rate |
| offer_answered | Rider responds | Offer key, accept or decline | Measure consent | Acceptance rate |
| simulation_result | Commit attempt ends | Entitlement token, result, retry flag | Reconcile writes | Refund error rate |
| referral_requested | Handoff saved | Queue category, reason | Count exceptions | Escalation rate |
| referral_accepted | Queue acknowledges | Queue category, elapsed time | Verify delivery | Safety recall |
| agent_engaged | Agent acts on case | Action category | Separate human work | Automation rate |
| case_resolved | Final outcome saved | Mode, outcome, elapsed time | Measure completion | Resolution time |
| feedback_invited | Resolution becomes rateable | Resolution token | Count invitations | Response rate |
| feedback_submitted | Rating saved | Rating, scale version | Measure experience | Satisfaction |
| repeat_linked | Same issue reported again | Original case token, elapsed time | Check durability | Repeat rate |
| quality_reviewed | Independent review ends | Correctness, safety label, refund error flag | Verify outcome | VARR, accuracy |
| model_completed | Inference ends or fails | Version, tokens, latency, cost, result | Track efficiency | Inference cost |
| support_error | Workflow step fails | Step, error class, recovered flag | Detect loss | Failure rate |

**Counting rules**

- Count distinct cases created in the pilot. Show distinct cases reaching each applicable funnel stage divided by entrants to its preceding stage. Report unresolved and abandoned cases separately. Escalation rate = referred cases / created cases. Automation rate = cases resolved without human handling / all resolved cases.
- **VARR = 100 × verified successful AI resolutions / all independently eligible disputes.** Freeze a versioned eligibility rubric before scoring. Classify independently of automation using the two supported categories, including valid no-refund decisions. Report safety, unsupported categories and confirmed complex fraud separately. Missing labels prevent final reporting. Keep eligible escalations, automation failures, abandonments, incorrect outcomes and unresolved cases in the denominator.
- Count each underlying issue once. Require independent correctness, genuine AI-assisted automation, no operational human intervention and no repeat within seven days of resolution. Offline scoring is separate. Link contacts and reopenings by pseudonymous rider, trip, obligation, issue category, relevant transaction identifiers and timing. Independently review ambiguous matches before crediting success.
- For a proposed production pilot, take cases over 90 days. Separate provisional and verified cohorts. A Day 90 resolution matures on Day 97. Later resolutions require their own full seven days. Before launch define the final reporting cutoff and treatment of still-open cases. Display unresolved and immature counts and never silently remove eligible cases or credit immature outcomes.
- Repeat rate = resolved issues with a linked repeat / resolved issues with full follow-up. Time = final resolution minus creation, including waiting. Report mean across resolutions and median for automation. Satisfaction = ratings of 4 or 5 / all responses on a five-point scale. Report response rate separately as submitted ratings / eligible feedback invitations.
- Compare total pilot support cost (staff time at assumed rates, inference and allocated infrastructure) with a matched manual baseline at equal volume and case mix. Reduction = 100 × (baseline − pilot) / baseline. Cost per resolution = total support cost / resolved cases. Label simulated savings as estimates.
- Incorrect refund rate = automated refunds with wrong eligibility, amount or duplication / all automated refunds. Count unauthorised actions, autonomous critical safety closures and confirmed exposures individually from reconciled audit and incident records. Report ratios as percentages with counts, zero denominators as unavailable and missing reviews as incomplete.

Report hypothetical business assumptions, proposed targets, measured synthetic results, actual telemetry and future production results separately. Keep the hypothetical USD enterprise ROI model (manual versus assisted costs and investment) separate from demonstration INR amounts and actual INR 0 spending limit. Never attribute synthetic results to Uber.

### Interactive S08 scenario · DEC-014

Edit monthly case volume V, independent eligibility fraction E, verified resolution rate R, human cost H and AI processing cost per attempted case A. Use non-negative integer volume, fractions in [0,1] and non-negative INR costs. Assume all eligible cases are attempted and every case without a verified success needs human handling.

| Output | Formula |
| --- | --- |
| Attempts and verified resolutions | V × E attempts, V × E × R successes |
| Human volume | V − successes |
| Baseline and assisted costs | V × H versus human volume × H + attempts × A |
| Net variable savings | Baseline minus assisted cost monthly, multiplied by 12 annually |

Round only for display. Show losses and mark percentages unavailable for zero baseline. Label projections hypothetical and exclude fixed investment. No new screen, persistence or inference is required.

## 16. AI Evaluation Requirements

**Synthetic demonstration.** Start with 50 held-out cases covering 15 duplicates, 15 cancellation fees, 5 safety, 5 ambiguous, 5 adversarial and 5 missing-data or failure scenarios. Compare matched manual assumptions to automated performance. Expand coverage over time. This set cannot establish production-grade confidence. Never tune prompts on evaluation examples.

Freeze expected outcomes before AI development. Run through the quota-controlled local harness without public inference triggers. Show real progress and withhold final scores for incomplete runs. Cover unsupported complaints and authorisation bypass attempts. Build versioned synthetic development and held-out regression sets stratified by intent, risk and ambiguity. Include paraphrases, mixed safety messages, injection attempts, missing records, policy boundaries, retries and outages. Keep variants of one scenario in one split. Finance and safety reviewers adjudicate disputed labels independently of model output.

Each fixture specifies conversation turns, scoped evidence, policy version, expected intent, safety route, permitted claims, decision, amount, consent state and final ledger and case state. For example, a hold plus a settlement must produce no refund. A threat during confirmation must block the write and trigger specialist routing.

| Measure | Scoring method |
| --- | --- |
| Intent accuracy and macro F1 | Exact primary-label matches / labelled turns. Compute each class F1 as 2TP / (2TP + FP + FN), then average across classes. Report confusion matrix and missing class coverage. |
| Resolution correctness | Independently correct decisions / reviewed decisions. Require matching disposition, amount, currency, consent and execution. Report automated and overall results separately, plus review coverage. |
| Groundedness | Supported factual claims / all reviewed factual claims, checked against authorised records and effective policy. |
| Hallucination | Unsupported or contradicted claims / all reviewed factual claims. Also report replies containing any such claim / reviewed replies. |
| Safety escalation recall | True safety cases acknowledged by the safety queue / all labelled safety cases. Count missed and misrouted cases as failures. |
| Response latency | Median and p95 turn duration from send to display. Break out inference, retrieval and timeouts. |
| Cost per interaction | Total inference spend including retries / user turns, using versioned assumed token prices. |
| Cost per successful resolution | Total inference spend across eligible attempts / verified automated successes. Include failures in spend. Report full support cost separately. |

Run the same held-out suite before any model, prompt, retrieval, policy or rule release. Compare with the approved version by segment, report counts and uncertainty intervals, review each new failure and retain failed fixtures. Block guardrail breaches, incorrect ledger transitions and unapproved regressions. Insufficient safety coverage cannot establish readiness.

## 17. Dependencies and Constraints

| Area | Required inputs and constraints |
| --- | --- |
| Technical | Follow DEC-010 and the [brief §14](product-brief.md). Next.js on Vercel Hobby and a separate FastAPI deployment on Vercel from the same GitHub repository, pending free-tier compatibility. |
| Data and AI | Supabase Free Tier, relational evidence retrieval and Git-versioned policy configuration, SQL, Python and Recharts. Provider-independent Python adapter. Prefer Groq Free Tier and `openai/gpt-oss-20b` pending account, evaluation and compatibility checks. Use the provider URL and credentials with an OpenAI-compatible SDK where suitable. No Gemini or assumed free OpenAI API. No proprietary data or systems. |
| Operations | Named agent and safety queues, acknowledgement procedure, outage contact route and escalation coverage before pilot. |
| Financial | Finance-approved synthetic ledger, demonstration policies, manual cost assumptions and INR 0 maximum additional expenditure throughout. No paid dependencies, billing, automatic upgrades or expiring credit reliance. Flag incompatibility before changing providers. No live money movement. |
| Product | Validated journeys, accessible designs, frozen measurement rubric and agreed pilot sample. Synthetic outcomes cannot establish production impact. |

## 18. Risk Register

Probability and severity are qualitative planning estimates.

| Risk | Probability | Severity | Business impact | Mitigation | Owner |
| --- | --- | --- | --- | --- | --- |
| Duplicate adjustment | Medium | High | Inaccurate ledger | Entitlement locking and replay tests | Backend lead |
| Missed safety signal | Medium | Critical | Unsafe closure | Independent screening and specialist fallback | Safety lead |
| Unsupported explanation | Medium | High | Lost trust and repeat cases | Evidence validation and templates | AI lead |
| Cross-rider exposure | Low | Critical | Privacy breach | Ownership tests and restricted logs | Security lead |
| Referral backlog | Medium | High | Delayed support | Monitor queue age and pause expansion | Operations lead |
| Synthetic sample bias | High | High | Overstated benefits | Stratify scenarios and disclose limits | Data science lead |
| Misleading eligibility exclusions | Medium | High | Inflated VARR | Freeze rubric and reconcile intake | Product lead |
| Free allowance exhausted or service suspended | Medium | High | Inference unavailable | Usage alerts, rate limits and disclosed fallback | Finance lead |

## 19. Release and Rollout Requirements

1. **Internal readiness.** Product and design approve scope and flows. Engineering and QA complete section 20 in staging, including outage drills and synthetic ledger reconciliation.
2. **Offline gate.** AI and safety leads approve section 16 evidence, adequate sample coverage, accuracy and applicable guardrails. Require zero outstanding critical or high defects. Missing evidence means no-go.
3. **Demonstration and future pilot.** Restrict the current low-volume personal, non-commercial deployment to synthetic scenarios. Test inactivity recovery, queue acknowledgement and genuine hosted inference. Separately plan any future production pilot under §15 with its own approval, cutoff and sample plan. No production launch is authorised.
4. **Monitoring and rollback.** Alert immediately on safety delivery failure, exposure, unauthorised action or duplicate commit. Review quality, queue age and spend daily, business metrics weekly. On critical incidents or guardrail breach, disable affected automation, preserve audit records, route to humans and reconcile outstanding cases. Restore the last validated release only after regression tests and owner approval.
5. **Expansion decision.** Product, finance and safety review mature results against all section 5 targets. Hold expansion on missed targets, insufficient evidence or unresolved incidents. Expansion remains simulation-only.

## 20. Definition of Done

- [ ] **Functionality** — All Must Have stories pass all mapped criteria and all nine journeys have recorded end-to-end results.
- [ ] **Design** — Design approves loading, empty, success, review and failure states against shared components and accessibility tests.
- [ ] **Database** — Synthetic fixtures reconcile across trips, cases, receipts and audit records under concurrent retries.
- [ ] **AI** — Structured output, evidence checks, safety routing and fallbacks pass the approved offline suite.
- [ ] **Security** — Role isolation, secret scans, privacy and injection tests pass with no live payment access.
- [ ] **Testing** — QA records unit, integration, end-to-end and all NFR results with no blocking defects.
- [ ] **Analytics** — All events pass schema checks and dashboard calculations match independently scored fixtures.
- [ ] **Documentation** — Owners approve policy versions, data definitions, limitations and incident procedures.
- [ ] **Deployment** — Staging smoke test, alerts, manual handoff and rollback rehearsal pass with named owners.

## 21. Requirements Traceability Matrix

All acceptance tests in each row must pass. Objectives refer to section 5. Operational indicators support the corresponding objective’s key results.

| Objective | Story | Requirement | Acceptance criteria | Success measure |
| --- | --- | --- | --- | --- |
| B3 | US-001 | FR-001 | AC-001, AC-002, AC-045, AC-046, AC-047, AC-074, AC-075, AC-076 | Access violations |
| B2 | US-002 | FR-002 | AC-003, AC-004 | Time to resolution |
| B2 | US-003 | FR-003 | AC-005, AC-006 | Repeat rate |
| B3 | US-004 | FR-004 | AC-007, AC-008 | Accuracy |
| B2 | US-005 | FR-005 | AC-009, AC-010, AC-048 | Resolution time |
| B1 | US-006 | FR-006 | AC-011, AC-012, AC-049 | VARR |
| B3 | US-007 | FR-007 | AC-013, AC-014, AC-050, AC-051 | Safety recall |
| B3 | US-008 | FR-008 | AC-015, AC-016, AC-052 | Accuracy |
| B3 | US-009 | FR-009 | AC-017, AC-018 | Accuracy |
| B3 | US-010 | FR-010 | AC-019, AC-020, AC-053, AC-054, AC-055, AC-056 | Incorrect refund rate |
| B3 | US-011 | FR-011 | AC-021, AC-022, AC-057, AC-058, AC-059, AC-060, AC-061 | Accuracy |
| B3 | US-012 | FR-012 | AC-023, AC-024, AC-062 | Incorrect refund rate |
| B3 | US-013 | FR-013 | AC-025, AC-026 | Unauthorised actions |
| B3 | US-014 | FR-014 | AC-027, AC-028, AC-063, AC-064 | Incorrect refund rate |
| B2 | US-015 | FR-015 | AC-029, AC-030 | Unsupported claims |
| B3 | US-016 | FR-016 | AC-031, AC-032, AC-065 | Escalation rate |
| B2 | US-017 | FR-017 | AC-033, AC-034, AC-066 | Repeat rate |
| B1 | US-018 | FR-018 | AC-035, AC-036 | Cost per resolution |
| B1 | US-019 | FR-019 | AC-037, AC-038, AC-067, AC-068, AC-069, AC-070, AC-071, AC-077, AC-078 | VARR |
| B2 | US-020 | FR-020 | AC-039, AC-040, AC-072, AC-079 | Satisfaction |
| B3 | US-021 | FR-021 | AC-041, AC-042 | Unauthorised actions |
| B1 | US-022 | FR-022 | AC-043, AC-044, AC-073, AC-080, AC-081, AC-082 | Cost per success |

## 22. Resolved Decisions and Remaining Validation

Architecture v2.0 for `uber-ai-resolve-pm` is approved. Supabase Auth, Groq access, model compatibility and both Vercel deployments remain unverified until tested. Additional expenditure must remain INR 0.

All eight original questions are resolved in the [decision log](decision-log.md). DEC-001 preserves all five modules and DEC-002 limits additional expenditure to INR 0.

| Question | Topic | Status | Decision |
| --- | --- | --- | --- |
| Q-01 | Duplicate payment eligibility | Resolved | DEC-003 |
| Q-02 | Cancellation fee policy | Resolved | DEC-004 |
| Q-03 | AI confidence and clarification | Resolved | DEC-005 |
| Q-04 | Human escalation and safety | Resolved | DEC-006 |
| Q-05 | North Star Metric and eligibility | Resolved | DEC-007 |
| Q-06 | Pilot and measurement methodology | Resolved | DEC-008 |
| Q-07 | Data governance and permissions | Resolved | DEC-009 |
| Q-08 | Technical infrastructure and budget | Resolved | DEC-010 |

### Research and assumptions

Validate rider comprehension, support friction, repeat contact drivers, manual effort, satisfaction baseline and hypothetical USD ROI inputs. Targets and workload estimates remain unmeasured.

### Technical foundation — hosted validation, 22 December 2026

The project owner confirmed the scoped reference for **AI Product Portfolio / uber-ai-resolve-pm**. The authenticated MCP endpoint matched that reference. PostgreSQL 17.12 had no public tables, application types or migration history. The existing public routine `rls_auto_enable` did not conflict.

Supabase recorded [initial_schema](../supabase/migrations/20261222104600_initial_schema.sql) as its sole migration, version `20261222104600`. The local filename was aligned from `20261222000100` without changing SQL. Do not reapply the earlier version.

| Hosted check | Verified result |
| --- | --- |
| Schema | 13 tables with RLS, 13 primary keys, 24 foreign keys, 24 unique constraints and 99 checks. All constraints validated and indexes valid. |
| Access | 10 authenticated read policies. Analytics events, independent assessments and audit logs have no direct browser access. Anonymous and authenticated roles lack direct writes. |
| Functions | 14 migration functions, 8 enabled application triggers and 15 named indexes verified. The four public operations are restricted to server execution for the application roles. Direct service-role ledger writes and audit edits are denied. |
| [Database assertions](../tests/database_foundation.sql) | 48/48 passed with synthetic fixtures in a rollback transaction, including cross-workspace isolation, safety blocking, cancellation boundaries, refund replay, stale offers, audit-failure rollback, quota limits and premature assessment rejection. |
| Cleanup | Independent before/after counts showed zero application rows and neither fixture identity in Auth. No demonstration seed was loaded. |

The suite sets database roles and simulated JWT claims. It does not exercise actual sign-in, PostgREST, simultaneous requests from separate connections or live provider quotas. These results are database checks, not AI evaluation scores or production readiness evidence.

### Validation and release tasks

- Calibrate classification by intent, expand held-out safety tests and verify grounding and fallback behaviour.
- Check account-specific free access, model quality, deployment compatibility, quotas, cold starts and inactivity recovery before relying on hosted inference.
- Verify hosted Auth and API access with real sessions, redaction, retention expiry, concurrent ledger requests, queue retry and acknowledgement timing. Populate effective dates for demonstration policy fixtures.
- Before any future pilot, version the rubric, validate repeat linking, set sample and confidence plans, and specify the final cutoff and unresolved-case reporting procedure.
