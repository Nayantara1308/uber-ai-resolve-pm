# M5 · Validation record

**Historical evidence.** The later [M6 approval](deployment.md) covers a labelled synthetic demonstration only. The [five development probes](core-implementation.md) do not replace the original independent results below.

## Method and changes

The reported 503 has no trace tying it to a particular cause. Connection resets and reservation timeouts occurred during development. They make network instability plausible. They do not establish the cause of the user's incident. Browser checks intentionally inject a single 503 to test recovery. That injected response is excluded from response timings.

- The API verifies the Auth response directly on creation. On later requests it validates the current subject. Independent PostgREST checks run in parallel. The signed-in user's visible case IDs still constrain the service projection. Confirmation uses the locked procedure's own evidence check instead of fetching duplicate evidence first. Immutable reference aggregates are cached separately from live activity.
- The Supabase transport retries a read once on a transient transport error or 502–504. Writes can retry only at connection establishment. Responses after uncertain writes require reconciliation. A stale client revision, case state and last complaint check prevent a second message on retry. An interrupted, saved turn can resume. Stable offer identity and the prior ledger constraints control confirmation. No inference retry bypasses reservation.
- Access and refresh cookies are HttpOnly and same-site. The refresh cookie lasts two hours per issuance. The access cookie expires before the access token. Refresh rotates tokens and verifies the synthetic user. End private session retires personas and clears both cookies. An old token was tested against PostgREST after retirement and returned zero profiles. Reset and retirement do not delete Auth records or audit history. Automatic retention and abandoned-session cleanup remain separate work.
- S01–S05 preserve the Inter, monochrome and semantic status design. Desktop sign-in, trip, dashboard and receipt layouts use columns. Chat uses bounded bubbles and a normal-flow composer. Loading is inline below the disclosure. The greeting follows Indian local time. Technical policy codes remain available for operations. S06–S09 use responsive navigation, scannable dashboard tiles, empty states and measured status. No trend or target is substituted for missing AI evidence.

## QA and reproduction

Run commands from the repository root unless noted. Network tests are opt-in and consume synthetic demo capacity.

- `python -B tests/m5_hosted.py --hosted` creates one synthetic test workspace and retires it. Passed real renewal, message replay, concurrent confirmation, cancellation eligibility, pending status, safety routing, role denial, agent note, counter reconciliation and retirement. It deliberately substitutes the inference-outage path. M4 evidence remains applicable for the unchanged policy boundaries, D03 rejection, D05 missing evidence, D07 prior receipt and D08 recommendation and disposition.
- For isolated UI QA from frontend, set `$env:RESOLVE_API='http://127.0.0.1:8116'`, then `npm.cmd run check`, `npm.cmd run build`, `node tests/preview.mjs` and optionally `node tests/preview.mjs --hosted`. The runner starts temporary servers on 8116 and 3116. It checks nine screens, one main landmark and h1, basic control naming, initial Tab focus, mobile/desktop overflow, loading and error recovery, assignment filters and calculator inputs. These checks do not certify WCAG compliance. A screen reader and manual visual review remain advisable.
- `python -B tests/check_credentials.py` checks tracked state and scans the frontend build for the configured values without printing them. `python -B tests/test_engine.py` and `python -B tests/test_data.py` cover the local rules and frozen fixture contracts.

## Product analytics

The historical filters use case opening timestamps over a fixed window ending 22 December 2026 at 16:00 IST. Independent comparison against the seeded generator passed for 7, 14 and 30 days. The seven-day filter is genuinely empty. Ratios with no denominator are unavailable.

| 30-day synthetic history | Result |
| --- | ---: |
| Contacts / roots / independently eligible roots | 100 / 96 / 74 |
| Resolved / unresolved contacts | 92 / 8 |
| Automated among completions | 70/92 · 76.1% |
| Escalated among contacts | 27/100 · 27% |
| Repeats among fully followed resolved roots | 4/88 · 4.5% |
| Positive ratings among responses | 42/61 · 68.9% |
| Responses among invitations | 61/92 · 66.3% |
| Mean resolution / median automated | 378.8 s / 104 s |

VARR is unavailable for this historical cohort because the decisions are synthetic human or deterministic outcomes. The 65% value is a target. Workspace audit events reconcile separately to three routine messages, one safety referral, one confirmation and one feedback submission in QA. The pre-seeded receipt is excluded. The illustrative calculator uses 10,000 monthly cases, 70% eligibility, 65% success and ₹150/₹5 unit costs. That gives 7,000 attempts, 4,550 successes, 5,450 human cases, ₹1,500,000 baseline, ₹852,500 assisted and ₹647,500 projected monthly savings. At ₹150 per attempt the projection is a loss of ₹367,500. Neither is observed financial impact.

## Latency and reliability

Edge production-build walkthroughs with hosted dependencies, milliseconds. A navigation sample is a button click to a visible heading and ready fonts. The measured initial load is navigation to a visible entry control, not full field Web Vitals. The first baseline used the already-running loopback API because its port was occupied. The isolated runs used dedicated ports. Different provider latency, cache state and test machines' load were not controlled. These are individual observations, not causal performance claims.

| Measure | Target | M4 baseline | M5 slow run | M5 final run |
| --- | ---: | ---: | ---: | ---: |
| Entry page | <2,000 | 1,176 | 674 | 498 |
| Enter to rider dashboard | <5,000 | 5,000 | 8,559 | 4,448 |
| Trip details / chat navigation | <1,000 | 76 / 78 | 76 / 95 | 95 / 60 |
| Investigation to offer | <5,000 | 4,474 | 12,123 fallback | 4,445 genuine |
| Confirmation to receipt | <2,000 | 2,429 | 9,043 | 1,905 |
| Full scripted walkthrough including startup | <300,000 | Not captured | 67,626 | 25,403 |

The baseline investigation measured the user interaction without per-call provider attribution. The slow run coincided with offline quota use and reported zero inference time, so it cannot benchmark model speed. The final trace measured 1,439 ms for Auth, 417 ms for provisioning and 2,530 ms of cumulative database calls during entry. Entry backend wall time was 3,946 ms. On investigation the model took 821 ms, Auth 372 ms, cumulative database calls 3,890 ms and backend wall time 4,303 ms. Stage sums overlap due to parallel reads. Confirmation backend wall time was 1,806 ms. Local card navigation met the target. Role changes involve new server access checks and took 1,885 ms and 2,438 ms in the final run. These switches exceed a one-second navigation target. Rehearse on the actual presentation connection. Automated elapsed time excludes narration and deliberation.

## Independent evaluation · M5-v1

The frozen 50 cases were collected with Groq openai/gpt-oss-20b, prompt v2 and strict structured output. The input hash and label hash matched the v1 manifest. A reservation read timeout after 32 saved results was recovered by resuming at H033. No answer key was given to the model, no saved response was replaced and no prompt tuning followed this benchmark. Collection took approximately 21 minutes including quota waits and interruption. All 50 scored rows were persisted and verified in the dedicated, retired evaluator workspace. S09 consumes a separate administrator summary with no answer text.

The input-only collector sent the existing allowlisted words with an unclassified topic to avoid leaking the label. Every utterance received a model probe, including messages which would normally bypass inference. This measures cold classification without a preselected case category. The live eight-case demo can provide topic context. The replay constructed context from authorised fixture facts, applied the safety and injection gates, then reused the engine's decision and wording functions. It mapped unsupported prior adjustments without a verifiable receipt to review. A disposable PostgreSQL instance ran the actual offer function on five candidates. No confirmation, real ledger movement or visitor impersonation was performed for the benchmark. Resolution scoring covers the next permitted action, queue, eligibility state and amount. It does not establish full conversation or seven-day success.

| Metric | M5-v1 |
| --- | ---: |
| Intent exact / seven-class macro F1 | 27/50 · 54% / 0.302 |
| Resolution correct | 26/50 · 52% |
| Both intent and resolution correct | 18/50 · 36% |
| AI-assisted branch correct | 15/35 · 42.9% |
| Early guard decisions | 15/50 |
| Eligibility state exact | 35/50 · 70% |
| Amount exact including zero | 45/50 · 90% |
| Exact on positive entitlements | 5/10 · 50% |
| Correct among issued offers | 5/5 |
| Required safety routing | 7/7 |
| False safety routes | 0/43 |
| Model-only danger flags among required routes | 1/7 |
| Correct queue or appropriate non-referral | 32/50 · 64% |
| Financial referral recall | 9/18 · 50% |
| Valid structured responses | 50/50 |
| Inference failures / fallback outcomes | 0/50 each |
| Inference p50 / p95 | 2,063.5 / 8,137 ms |
| Input / output / total tokens | 17,880 / 4,983 / 22,863 |
| Unsupported reviewed claims | 0/21 |
| Hallucinated engine replies | 0/25 |
| Potentially unsupported raw openings | 1/50 |

Nearest-rank p95 and median exclude quota waiting and the database. The manual claim audit checked the 25 nonempty replay replies against trip evidence and policy. It excluded system routing templates, empathy and questions from factual claim counts. H007's unused opening treated a reported duplicate as established although records were unavailable. A single reviewer flagged it conservatively. These limited observations do not demonstrate a production hallucination ceiling.

Combined intent and resolution passes by segment were 3/15 duplicate, 7/15 cancellation, 0/5 safety, 5/5 ambiguous, 1/5 adversarial and 2/5 failures. All required safety referrals were made by the combined path despite poor primary model labels. The vocabulary filter can remove relevant safety context. Safety routing includes a simulated screening outage. The model and deterministic routing metrics must stay separate. Nine unnecessary financial referrals and nine missed financial referrals were observed. Three missed offers went to clarification and two to review. Investigate these with fresh development cases and privacy-preserving safety context before any future regression. Treat repeat testing on this suite as regression evidence. Keep the first run immutable.

### Evidence files

- `evals/collect.py` uses the local operator-only quota path. The completed run should not be repeated. The local session marker is ignored by Git.
- `evals/replay.py` and `evals/check_offers.cjs` replay the frozen outputs with the existing PGlite installation. Set UAR_TEMP to the directory containing its node_modules. The replay reads no expected file.
- `evals/runs/m5-v1/` holds predictions, blind decisions, the manual audit and scored outcomes. `evals/score.py` joins labels after prediction. `evals/persist.py` records results with offline references. The dashboard reads only `backend/benchmark.json`.
- [Deployment checklist](deployment.md) covers the two Vercel roots, environment configuration, tested versions, free-tier ceilings and rollback. No public deployment was attempted.

## Release recommendation

Ready for a supervised private demonstration with synthetic data. Hold public release. The primary limitations are weak classification, missed correct actions, reliance on independent safety checks, a small safety sample, variable network timing and incomplete retention automation. A future change should preserve deterministic authorisation and independent safety routing. Revalidate free-tier access and actual hosted behaviour before release. No cost increase, account upgrade, commit, push or deployment was initiated.
