# Release record and handover

**Approved for a synthetic portfolio demonstration only.** Independent of Uber. No real payments, safety dispatch or customer records. Additional spend is capped at ₹0.

| Milestone | Delivered evidence |
| --- | --- |
| M1 · Feasibility | [Technology and free-tier decisions](decision-log.md) |
| M2 · Experience | [Nine approved Stitch screens and design system](../design/stitch/) |
| M3 · Data | [Reproducible reference data and frozen evaluation cases](datasets.md) |
| M4 · Implementation | [Five modules, isolated visitors and deterministic financial controls](core-implementation.md) |
| M5 · Validation | [Independent v2 results](m5-validation.md) and separate v3 development probes |
| M6 · Hosting | Both production targets reached READY on 22 December 2026 via the Vercel CLI. The recorded source was `96d2755` on `feature/product-foundation` with local changes flagged. |

### Independent intake release · 23 December 2026

The project owner applied [rider intake](../supabase/migrations/20261223000100_rider_intake.sql) through SQL Editor on `uber-ai-resolve-pm` and verified browser access false and backend access true for both functions. **Do not execute the file again.** SQL Editor application and migration tracking are separate. On a verified link, compare `supabase migration list --remote` with the three local versions. Only if the intake version is missing, use [history-only repair](https://supabase.com/docs/guides/deployment/database-migrations) with `supabase migration repair 20261223000100 --status applied --remote` and check the list again. Never replay or revert earlier versions to resolve naming differences.

The release adds original complaints on owned trips alongside the eight scenarios. The local extension passed eight offline Python checks, TypeScript validation and a disposable database workflow covering replay, scope, financial integrity and safety. No new independent AI score is claimed.

| Existing Vercel Hobby project | Root | Production alias |
| --- | --- | --- |
| uber-ai-resolve-api | `backend/` · FastAPI | [Backend](https://uber-ai-resolve-api.vercel.app) |
| uber-ai-resolve | `frontend/` · Next.js | [Rider and dashboards](https://uber-ai-resolve.vercel.app) |

Keep manual deployments. GitHub automatic integration is deferred. From the approved clean revision on `main`, verify each directory's existing project link. Run `vercel deploy --prod` inside the backend first and await READY before deploying the frontend the same way. Retain existing production variables. The Next.js server route forwards same-origin requests and session cookies to the backend. Keep deployment IDs and Git revision together in the release report.

For this release, submit **one** original fictional issue, retrieve its reference after refresh, check AI or fallback attribution, and verify assigned review and administrator counters in the same workspace. Do not retry a submission to verify persistence. Production availability and a successful single interaction do not establish general model quality.

## Historical M5 preflight

The following checklist records earlier planning and testing. It does not indicate pending deployment approval or require rerunning M5 for the intake release. The runtime API route supersedes the earlier build-time rewrite.

## Local preflight

1. From the project root run `git check-ignore backend/.env`. It must print the path. `git ls-files backend/.env` must return nothing. Keep secrets out of tickets, screenshots, browser configuration and logs.
2. In the backend use Python 3.13 and the pinned requirements. For live local use, start `python -B -m uvicorn backend.app:app --host 127.0.0.1 --port 8100` from the repository root. The standalone preview has no hosted writes.
3. From frontend on Node 26 run `npm.cmd ci` on a fresh checkout, set `$env:RESOLVE_API='http://127.0.0.1:8100'`, then run `npm.cmd run check` and `npm.cmd run build`. The rewrite is selected at build time. The isolated browser suite uses a separate build with port 8116 and starts its own servers on ports 8116 and 3116. Never deploy either loopback build.
4. From the root run `python -B tests/check_credentials.py`, `python -B tests/test_data.py` and `python -B tests/test_engine.py`. Review all files before staging. The private local run marker, credentials and caches must remain ignored. The frontend needs no database or inference keys.
5. Ensure both existing migrations and the locked M3 reference are present once. Do not replay the seed or create another reference. Keep the frozen suite and its answer key outside both build roots.

## Only after release approval

1. Verify the project still qualifies for [Vercel Hobby](https://vercel.com/docs/plans/hobby) personal non-commercial use. Create two projects from the same authorised revision, rooted separately at backend and frontend. Disable source inclusion outside each root. Reserve the exact frontend HTTPS origin. Keep production and preview credentials separate.
2. Use the [Python runtime](https://vercel.com/docs/functions/runtimes/python) for backend with Python 3.13, app.py and requirements.txt. Configure SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, SUPABASE_SECRET_KEY and GROQ_API_KEY only in protected backend settings. Set FRONTEND_ORIGIN to the exact HTTPS frontend origin, without a path or trailing slash. Leave anonymous signup disabled. Keep the evaluation runner and preview off the deployment.
3. Use Next.js defaults for frontend on [Node 26](https://vercel.com/docs/functions/runtimes/node-js/node-js-versions). Set only RESOLVE_API to the backend HTTPS origin without a trailing slash. The browser calls the same-origin /api/workspace rewrite. Rebuild if the target changes. Do not expose any credentials through NEXT_PUBLIC variables.
4. Verify proxy origin forwarding, both HttpOnly Secure SameSite cookies, refresh rotation, two independent visitors, impersonation denial, a synthetic duplicate correction and the receipt. End both sessions. Verify the administrator report is aggregate-only. Check cold and warm timings and narrow layouts. Check that the deployed backend includes the reviewed benchmark summary, with no raw prompts, labels or provider keys.
5. If smoke tests fail, restrict access, roll back to the previously approved compatible frontend and backend pair or leave both offline. Retain receipts, audit history and migration state. Never rerun financial actions to recover a display timeout. Refresh first.

## Free-tier and operational gates

- [Vercel function limits](https://vercel.com/docs/functions/limitations) list a 300-second Hobby maximum with Fluid compute. Local browser requests have an 80-second timeout. Local tests cannot prove hosted proxy limits, uptime or cold-start performance. No cron, queue or external observability service is provisioned.
- [Supabase Free](https://supabase.com/docs/guides/platform/billing-on-supabase) lists a 500 MB database and 50,000 monthly active users. The app caps successful provisioning at 30 workspaces in a rolling day. This is not an account quota guarantee. Check database storage, Auth usage, egress and inactivity before presenting. Public access also needs abuse protection for session creation. Historical cleanup and user deletion require retention review and separate approval.
- [Groq rate limits](https://console.groq.com/docs/rate-limits) list 10 requests/minute, 100/day, 8,000 tokens/minute and 200,000/day for the free GPT-OSS-20B model at review. Verify account limits independently before each release. The database reserves a conservative token bound before inference. Both modes share 3 requests/minute and 7,500 tokens/minute. Visitors get 10 calls/workspace/day and a normal 30-call, 100,000-token daily pool. The offline runner has a shared maximum of 85 requests and 180,000 tokens per day. While the entire scored run is within 23 hours, the visitor global ceiling accounts for up to 50 already recorded probes, bounded at 80 requests and 180,000 tokens. As the run ages out the stricter normal ceiling can temporarily cause fallback. Never enable paid spillover.
- Check actual plan and billing dashboards before publishing. Local validation did not inspect billing statements or other projects. No deployment or paid service was activated.
