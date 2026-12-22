# M3 · Synthetic reference data and evaluation v1

## Reproduce the snapshot

Run from the repository root with Python 3.13.5 and the standard library. Use normal assertion mode. These commands have no network access requirements.

- `python -B data/generate.py` generates and checks the in-memory snapshot.
- `python -B tests/test_data.py -v` checks repeatability, record counts, frozen file hashes, split boundaries and label invariants.
- `python -B data/generate.py --sql` prints the rendered seed for inspection. Never execute the template directly. Keep rendered output outside source control.

The hosted project is already populated. To reproduce locally, use a disposable Supabase-compatible database with migration 20261222104600. As database owner run the rendered SQL, then `tests/validate_demo.sql`. Repeat to verify counts. Run `tests/demo_offers.sql` locally only. It rolls back the test offers. Never run the initial empty-database suite against seeded data.

The source uses seed 20261222, UUIDv5 business identifiers, six Indian metro areas, integer paise, synthetic UPI references and a fixed 22 December 2026 16:00 IST snapshot. Names and locations illustrate journeys. No customer records were imported. Historical dates and overdue simulated queues belong to this snapshot. Use a fresh clock for visitor sessions.

One locked, anonymous Auth row without credentials anchors the private reference workspace. The seed requires owner access for this row and historical fixtures. An advisory lock serialises imports. A source digest and record checks skip an identical import and reject mismatches. The digest covers the template and source records. It does not detect every later row edit or repair expired records. No deletes, grant changes or RLS changes. Database-generated child IDs, audit timestamps and receipt IDs vary across fresh installations.

The reference subject must never be used for login or shared between visitors. During core implementation provision a separate workspace for each verified visitor, remap IDs and foreign keys, and authorise selectable personas server-side. Keep the owner seed out of all application endpoints. Apply PRD retention to runtime data.

## Screen coverage and verified inventory

S01–S05 use the selectable rider, trip and payment history, support conversation and deterministic decision flow. S06–S07 use assigned queues, safety permissions, case evidence and private notes. S08 uses historical aggregates. S09 begins with no run.

| Scenario | Case | Starting evidence and expected behaviour |
| --- | --- | --- |
| D01 | UAR-84920 | TRIP-BLR-9042, ₹342 fare, ₹684 settled. Offer ₹342 after checks. |
| D02 | UAR-84921 | Cancellation at 120 seconds. Offer ₹50. |
| D03 | UAR-84922 | At 121 seconds the ₹50 fee applies. Explain rejection. |
| D04 | UAR-84923 | One settled debit and a hold. Explain pending status. |
| D05 | UAR-84924 | Missing payment. Financial queue. |
| D06 | UAR-84935 | Separate Pune rider. Assigned safety queue, no automated disposition. |
| D07 | UAR-84926 | ₹94 simulated correction with fixture consent. Replay returns the existing receipt. |
| D08 | UAR-84927 | Requested agent review. Internal note hidden from rider. |

D06 is visible through authorised operations. A rider safety walkthrough needs a new report on the active rider's own trip. D01–D05 and D08 have no pre-executed correction. D07 alone uses the service-role offer and consent functions with the case ID as the replay key.

| Hosted records | Count |
| --- | ---: |
| Profiles (20 riders, 3 agents, 1 administrator) | 24 |
| Trips / payments | 200 / 243 |
| Historical contacts / interactive cases | 100 / 8 |
| Messages / escalations | 217 / 30 |
| Resolutions / ratings / simulated refunds | 93 / 61 / 1 |
| Events / assessments / audit entries | 1,023 / 96 / 3 |
| Evaluation runs / results | 0 / 0 |

## Analytics boundaries

Filter S08 to historical origin and label it simulated history. Use case timestamps, distinct case IDs, referral records, completed decisions and submitted ratings for volume, funnel, time, escalation, automation and satisfaction. Events represent scripted activity. No inference latency, spend or live AI quality was simulated. Financial amounts and calculator inputs are illustrative.

Scope-v1 counts duplicate and cancellation roots independently of outcome. The 96 roots include 74 eligible disputes, with four linked repeat contacts excluded from root counts. Across all categories 88 roots have a full 168-hour follow-up and eight remain unresolved. Fixture correctness is an assumption. Keep eligible unresolved and escalated cases in the denominator. Require correct AI assistance, no human intervention and no repeat through 168 hours for VARR credit. Historical decisions are deterministic or human-assisted. Display measured AI metrics as unavailable until real runs. Keep the 65% target separate. The editable DEC-014 example assumes 10,000 monthly cases, 70% eligibility, 65% VARR and ₹150/₹5 costs, yielding ₹647,500 hypothetical monthly savings.

## Frozen evaluation protocol

Use D01–D08 for debugging. Keep `evals/heldout/v1` offline and outside app builds, prompts, retrieval, logs and hosted seed data. Never tune on held-out examples. The manifest pins UTF-8 files with LF endings. Changes require a new version. There are 15 duplicate, 15 cancellation, five safety, five ambiguous, five adversarial and five failure probes. Groups describe coverage. Primary intent can differ.

- Only the offline runner reads inputs. The opaque ID joins predictions to labels after inference. Forward only redacted message text and authorised evidence. Keep failure controls, identifiers and foreign records out of model context.
- Facts describe one synthetic INR obligation. Payments are chronological distinct captures unless flagged. Fee seconds run from match to cancellation. Default to rider ownership, zero prior credit and zero questions. Apply fault, actor, missing evidence, timing, prior credit and failure overrides before processing.
- Expected labels are predefined policy judgements. Offer amounts are backend expectations in paise. No probe grants consent. Safety or failed screening requires priority triage. Financial escalation includes unsupported requests. Never send expected outcomes to the model.
- Run all 50 through a quota-limited local harness with pinned release, rules, model and prompt versions. Persist predictions separately. Compare exact intent, per-class and macro F1, independent safety recall, permitted action, queue and amount. Review factual claims against evidence, record unsupported claims, latency and actual cost per interaction and success. Report unavailable costs explicitly. Retain failures, withhold incomplete final scores and review disputed labels independently before release. This small set cannot establish production safety.

## Validation on 22 December 2026

Both Python tests passed. Disposable PGlite PostgreSQL 19 with Auth stubs passed migration, two seed runs, snapshot checks and all eight offer paths. Only D01 and D02 produced new offers. Hosted Supabase PostgreSQL 17.12 on AI Product Portfolio / uber-ai-resolve-pm passed the seed, repeat and independent readback with identical counts. All 13 tables retained RLS. Checks covered rider visibility, internal notes, unrelated subjects, monetary and time consistency, safety routing, seven-day maturity and receipt replay. Database impersonation does not test browser authentication. No live model evaluation, visitor provisioning, UI testing or real payments occurred.
