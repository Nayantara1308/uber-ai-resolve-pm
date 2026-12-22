-- uber-ai-resolve-pm | Supabase PostgreSQL | synthetic data only
-- One fresh authenticated demo subject per workspace. Never reuse an auth subject
-- across visitors. Reset rotates the subject and revokes the previous personas.
-- Execute as migration owner. No fixtures, grants on auth.users or network calls.
create schema uar_private;
revoke all on schema uar_private from public, anon, authenticated, service_role;

create table public.profiles (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references auth.users(id) on delete restrict,
  display_name text not null check (btrim(display_name) <> ''),
  city text not null,
  role text not null check (role in ('rider','support_agent','administrator')),
  safety_authorized boolean not null default false check (not safety_authorized or role='support_agent'),
  selectable boolean not null default false,
  is_active boolean not null default true,
  is_current boolean not null default false,
  created_at timestamptz not null default now(),
  check (not is_current or (selectable and is_active)),
  unique (workspace_id,id),
  unique (workspace_id,id,role)
);
create unique index profiles_active_persona on public.profiles(workspace_id) where is_current;

create table public.trips (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null,
  trip_ref text not null,
  rider_id uuid not null,
  rider_role text generated always as ('rider'::text) stored,
  city text not null, pickup text not null, destination text not null,
  service_type text not null, driver_name text, vehicle_ref text,
  distance_metres integer check (distance_metres >= 0),
  status text not null check (status in ('completed','cancelled')),
  trip_at timestamptz not null,
  matched_at timestamptz, started_at timestamptz, completed_at timestamptz,
  cancelled_at timestamptz, cancelled_by text check (cancelled_by in ('rider','driver','platform')),
  platform_fault_verified boolean not null default false,
  exemption_code text check (exemption_code in ('verified_platform_fault')),
  fare_paise bigint not null check (fare_paise >= 0),
  fare_components jsonb not null default '{}' check (jsonb_typeof(fare_components)='object'),
  currency text not null default 'INR' check (currency='INR'),
  check (completed_at is null or started_at is null or completed_at >= started_at),
  check (status <> 'completed' or (cancelled_at is null and cancelled_by is null)),
  check (status <> 'cancelled' or completed_at is null),
  foreign key (workspace_id,rider_id,rider_role) references public.profiles(workspace_id,id,role),
  unique (workspace_id,trip_ref), unique(workspace_id,id), unique(workspace_id,rider_id,id)
);
create index trips_history on public.trips(workspace_id,rider_id,trip_at desc);

-- Exactly one fare and one cancellation obligation possible per trip in v1.
-- The tuple (trip_id,charge_type) is the obligation. No caller-supplied grouping key.
create table public.payments (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null,
  trip_id uuid not null,
  charge_type text not null check (charge_type in ('fare','cancellation')),
  capture_id text check (capture_id is null or btrim(capture_id) <> ''),
  upi_reference text, method text not null default 'UPI' check (method='UPI'),
  amount_paise bigint not null check (amount_paise > 0),
  currency text not null default 'INR' check (currency='INR'),
  status text not null check (status in ('pending','settled','failed','reversed')),
  initiated_at timestamptz not null, settled_at timestamptz, reversed_at timestamptz,
  check (status <> 'settled' or (capture_id is not null and settled_at is not null)),
  check (status not in ('pending','failed') or settled_at is null),
  check ((status='reversed') = (reversed_at is not null)),
  check (settled_at is null or settled_at >= initiated_at),
  check (reversed_at is null or reversed_at >= coalesce(settled_at,initiated_at)),
  foreign key (workspace_id,trip_id) references public.trips(workspace_id,id),
  unique (workspace_id,capture_id), unique (workspace_id,upi_reference),
  unique (workspace_id,trip_id,id)
);
create index payments_evidence on public.payments(workspace_id,trip_id,charge_type,status);

create table public.support_cases (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null,
  case_ref text not null, rider_id uuid not null, trip_id uuid,
  rider_role text generated always as ('rider'::text) stored,
  root_case_id uuid, issue_key text not null check (btrim(issue_key)<>''),
  category text not null check (category in ('duplicate','cancellation','pending','missing','safety','ambiguous','unsupported')),
  status text not null default 'created' check (status in ('created','investigating','awaiting_clarification',
    'awaiting_confirmation','escalated','human_review','resolved','reopened','closed')),
  priority text not null default 'medium' check (priority in ('low','medium','high','critical')),
  safety_status text not null default 'unscreened' check (safety_status in ('unscreened','clear','suspected','confirmed')),
  clarification_count smallint not null default 0 check (clarification_count between 0 and 2),
  human_intervention boolean not null default false,
  data_origin text not null default 'demo' check (data_origin in ('demo','historical')),
  revision bigint not null default 1,
  opened_at timestamptz not null default now(), resolved_at timestamptz, closed_at timestamptz,
  check (root_case_id is distinct from id),
  check (resolved_at is null or resolved_at >= opened_at),
  check (closed_at is null or closed_at >= coalesce(resolved_at,opened_at)),
  check (status <> 'resolved' or resolved_at is not null),
  check (status <> 'closed' or closed_at is not null),
  check (status not in ('resolved','closed') or human_intervention or
    (category <> 'safety' and safety_status='clear')),
  check (status <> 'awaiting_confirmation' or (safety_status='clear' and category in ('duplicate','cancellation') and trip_id is not null)),
  foreign key (workspace_id,rider_id,rider_role) references public.profiles(workspace_id,id,role),
  foreign key (workspace_id,rider_id,trip_id) references public.trips(workspace_id,rider_id,id),
  unique (workspace_id,case_ref), unique (workspace_id,id),
  unique (workspace_id,id,trip_id), unique (workspace_id,id,rider_id,issue_key),
  foreign key (workspace_id,root_case_id,rider_id,issue_key)
    references public.support_cases(workspace_id,id,rider_id,issue_key)
);
create index cases_history on public.support_cases(workspace_id,rider_id,opened_at desc);
create index cases_trip on public.support_cases(workspace_id,trip_id);
create index cases_repeat on public.support_cases(workspace_id,issue_key,opened_at);
create unique index cases_single_root on public.support_cases(workspace_id,rider_id,issue_key) where root_case_id is null;

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null, case_id uuid not null, sender_id uuid,
  sender_type text not null check (sender_type in ('rider','support_agent','ai','system')),
  message_type text not null, content text not null check (length(content) between 1 and 8000),
  visibility text not null default 'public' check (visibility in ('public','internal')),
  response_source text not null check (response_source in ('human','ai','deterministic','system')),
  ai_metadata jsonb not null default '{}' check (jsonb_typeof(ai_metadata)='object'),
  client_message_id uuid not null default gen_random_uuid(),
  created_at timestamptz not null default now(),
  check ((sender_type in ('rider','support_agent')) = (sender_id is not null)),
  check ((sender_type='ai') = (response_source='ai')),
  check (message_type <> 'note' or visibility='internal'),
  foreign key (workspace_id,case_id) references public.support_cases(workspace_id,id),
  foreign key (workspace_id,sender_id) references public.profiles(workspace_id,id),
  unique (workspace_id,case_id,client_message_id)
);
create index messages_history on public.messages(workspace_id,case_id,created_at);

create table public.resolutions (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null, case_id uuid not null, trip_id uuid, payment_id uuid,
  version integer not null check (version > 0),
  policy_version text, rules_version text not null,
  eligibility text not null check (eligibility in ('eligible','ineligible','review')),
  decision_type text not null check (decision_type in ('refund','explanation','no_refund','human_disposition')),
  decision_mode text not null check (decision_mode in ('ai_assisted','deterministic','human_assisted')),
  reason_code text not null, amount_paise bigint not null check (amount_paise >= 0),
  currency text not null default 'INR' check (currency='INR'),
  evidence_snapshot jsonb not null default '{}' check (jsonb_typeof(evidence_snapshot)='object'),
  case_revision bigint not null,
  status text not null default 'proposed' check (status in ('proposed','completed','declined','superseded')),
  confirmed_by uuid, confirmed_at timestamptz, completed_at timestamptz,
  rating smallint check (rating between 1 and 5), feedback_invited_at timestamptz, feedback_at timestamptz,
  created_at timestamptz not null default now(),
  check (payment_id is null or trip_id is not null),
  check ((decision_type='refund' and eligibility='eligible' and amount_paise > 0 and payment_id is not null
    and policy_version is not null) or (decision_type <> 'refund' and amount_paise=0)),
  check ((confirmed_by is null) = (confirmed_at is null)),
  check ((status='completed') = (completed_at is not null)),
  check ((status='completed' and decision_type='refund') = (confirmed_by is not null)),
  check ((rating is null) = (feedback_at is null)),
  check (rating is null or (status='completed' and feedback_invited_at is not null and feedback_at >= feedback_invited_at)),
  foreign key (workspace_id,case_id) references public.support_cases(workspace_id,id),
  foreign key (workspace_id,case_id,trip_id) references public.support_cases(workspace_id,id,trip_id),
  foreign key (workspace_id,trip_id,payment_id) references public.payments(workspace_id,trip_id,id),
  foreign key (workspace_id,confirmed_by) references public.profiles(workspace_id,id),
  unique (workspace_id,case_id,version), unique(workspace_id,case_id,id),
  unique (workspace_id,id,payment_id,amount_paise)
);
create unique index resolutions_current on public.resolutions(workspace_id,case_id) where status='proposed';

-- Exactly one full correction per disputed capture in v1. A new case or key
-- cannot create a second entitlement. Partial/conflicting corrections go to review.
create table public.simulated_refunds (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null, refund_ref text not null,
  resolution_id uuid not null unique, payment_id uuid not null,
  idempotency_key uuid not null, amount_paise bigint not null check (amount_paise > 0),
  currency text not null default 'INR' check (currency='INR'),
  executed_at timestamptz not null default now(),
  foreign key (workspace_id,resolution_id,payment_id,amount_paise)
    references public.resolutions(workspace_id,id,payment_id,amount_paise),
  unique(workspace_id,refund_ref), unique(workspace_id,idempotency_key),
  unique(workspace_id,payment_id)
);

create table public.escalations (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null, case_id uuid not null,
  queue_type text not null check (queue_type in ('financial','safety')),
  priority text not null check (priority in ('low','medium','high','critical')),
  reason_code text not null, summary text not null, assigned_agent_id uuid,
  agent_role text generated always as ('support_agent'::text) stored,
  status text not null default 'pending' check (status in ('pending','delivered','acknowledged','in_review','completed')),
  delivery_attempts integer not null default 0 check (delivery_attempts >= 0),
  last_error_code text, next_retry_at timestamptz, acknowledged_at timestamptz, completed_at timestamptz,
  created_at timestamptz not null default now(),
  check (queue_type <> 'safety' or priority in ('high','critical')),
  check (status not in ('acknowledged','in_review','completed') or acknowledged_at is not null),
  check (status not in ('in_review','completed') or assigned_agent_id is not null),
  check ((status='completed') = (completed_at is not null)),
  check (acknowledged_at >= created_at and completed_at >= acknowledged_at),
  foreign key (workspace_id,case_id) references public.support_cases(workspace_id,id),
  foreign key (workspace_id,assigned_agent_id,agent_role) references public.profiles(workspace_id,id,role)
);
-- Simulated deadline = created_at + 5 minutes (safety) or 24 hours (financial).
create unique index escalation_active on public.escalations(workspace_id,case_id,queue_type) where completed_at is null;
create index escalation_queue on public.escalations(workspace_id,queue_type,status,created_at);
create index escalation_assignment on public.escalations(workspace_id,assigned_agent_id,case_id);

create table public.analytics_events (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references auth.users(id),
  case_id uuid, session_key uuid not null, issue_key text,
  data_origin text not null check (data_origin in ('demo','historical')),
  event_name text not null check (event_name in ('support_opened','case_created','intent_assessed',
    'clarification_requested','evidence_checked','eligibility_labelled','decision_recorded','offer_viewed',
    'offer_answered','simulation_result','referral_requested','referral_accepted','agent_engaged',
    'case_resolved','feedback_invited','feedback_submitted','repeat_linked','quality_reviewed',
    'model_completed','support_error')),
  properties jsonb not null default '{}' check (jsonb_typeof(properties)='object'),
  release_version text not null, occurred_at timestamptz not null default now(),
  foreign key (workspace_id,case_id) references public.support_cases(workspace_id,id)
);
create index analytics_funnel on public.analytics_events(workspace_id,data_origin,event_name,occurred_at);

create table public.case_assessments (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null, case_id uuid not null, resolution_id uuid,
  rider_id uuid not null, issue_key text not null,
  assessment_version integer not null check (assessment_version > 0),
  rubric_version text not null, assessment_source text not null check (assessment_source in ('fixture','independent_reviewer')),
  eligibility text not null check (eligibility in ('eligible','ineligible','pending')),
  reason_code text not null,
  correctness text not null check (correctness in ('correct','incorrect','unverified')),
  human_intervention boolean not null,
  repeat_status text not null check (repeat_status in ('pending','none','confirmed','uncertain')),
  repeat_case_id uuid, verified_at timestamptz, created_at timestamptz not null default now(),
  check (verified_at is null or (resolution_id is not null and eligibility <> 'pending'
    and correctness <> 'unverified' and repeat_status in ('none','confirmed'))),
  check (repeat_case_id is null or repeat_status='confirmed'),
  foreign key (workspace_id,case_id,rider_id,issue_key) references public.support_cases(workspace_id,id,rider_id,issue_key),
  foreign key (workspace_id,case_id,resolution_id) references public.resolutions(workspace_id,case_id,id),
  foreign key (workspace_id,repeat_case_id,rider_id,issue_key) references public.support_cases(workspace_id,id,rider_id,issue_key),
  unique(workspace_id,case_id,assessment_version)
);

-- workspace_id is a restricted access key, never exported as telemetry.
-- On expiry of a case or account retain only detached pseudonymous audit data.
create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid, case_id uuid,
  actor_reference text not null, actor_type text not null,
  action text not null, reason_code text, result text not null,
  correlation_id uuid not null default gen_random_uuid(),
  metadata jsonb not null default '{}' check (jsonb_typeof(metadata)='object'),
  created_at timestamptz not null default now(),
  check (case_id is null or workspace_id is not null),
  foreign key (workspace_id,case_id) references public.support_cases(workspace_id,id) on delete set null,
  foreign key (workspace_id) references auth.users(id) on delete set null
);
create index audit_history on public.audit_logs(workspace_id,case_id,created_at);
create index audit_quota on public.audit_logs(created_at) where action='inference_reserved';

-- Only the trusted offline runner writes benchmark data. A workspace may
-- import sanitised results, never live rider evidence or a different workspace's rows.
create table public.evaluation_runs (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references auth.users(id),
  run_ref text not null, dataset_version text not null, dataset_hash text not null,
  provider text not null check (provider not ilike '%gemini%'),
  model_id text not null check (model_id not ilike '%gemini%'),
  prompt_version text not null, rules_version text not null, policy_versions jsonb not null,
  status text not null default 'draft' check (status in ('draft','queued','running','completed','failed','cancelled')),
  expected_case_count integer not null default 50 check (expected_case_count > 0),
  started_at timestamptz, completed_at timestamptz, error_code text,
  check (status not in ('running','completed') or started_at is not null),
  check (status <> 'completed' or (completed_at is not null and completed_at >= started_at)),
  unique(workspace_id,id), unique(workspace_id,run_ref)
);
create table public.evaluation_results (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null, run_id uuid not null,
  test_ref text not null, category text not null,
  expected_output jsonb not null check (jsonb_typeof(expected_output)='object'),
  actual_output jsonb not null check (jsonb_typeof(actual_output)='object'),
  classification_correct boolean, resolution_correct boolean,
  supported_claims integer, total_claims integer,
  latency_ms integer check (latency_ms >= 0),
  input_tokens integer check (input_tokens >= 0), output_tokens integer check (output_tokens >= 0),
  passed boolean not null, failure_reason text, diagnostics jsonb not null default '{}',
  check (passed or nullif(btrim(failure_reason),'') is not null),
  check ((supported_claims is null) = (total_claims is null) and supported_claims between 0 and total_claims),
  foreign key (workspace_id,run_id) references public.evaluation_runs(workspace_id,id),
  unique(workspace_id,run_id,test_ref)
);

-- Serialize result insertion against finalisation. Never present a partial run as complete.
create function uar_private.check_run() returns trigger language plpgsql set search_path='' as $$
begin
  if tg_table_name='evaluation_results' then
    perform 1 from public.evaluation_runs where workspace_id=new.workspace_id and id=new.run_id
      and status='running' for update;
    if not found then raise exception 'run is not running'; end if;
  else
    if tg_op='UPDATE' and old.status='completed' then raise exception 'final run'; end if;
    if new.status='completed' and (select count(*) from public.evaluation_results
      where workspace_id=new.workspace_id and run_id=new.id) <> new.expected_case_count
    then raise exception 'incomplete run'; end if;
  end if;
  return new;
end; $$;
create trigger verify_run before insert or update on public.evaluation_runs
for each row execute function uar_private.check_run();
create trigger verify_result before insert on public.evaluation_results
for each row execute function uar_private.check_run();

create function uar_private.check_assessment() returns trigger language plpgsql set search_path='' as $$
begin
  if new.verified_at is not null and (new.verified_at > clock_timestamp() or not exists (
      select 1 from public.resolutions r join public.support_cases c on c.id=r.case_id
      where r.id=new.resolution_id and r.case_id=new.case_id and r.workspace_id=new.workspace_id
        and c.root_case_id is null and r.status='completed'
        and new.verified_at >= r.completed_at + interval '168 hours'
        and (new.repeat_status <> 'none' or not exists (
          select 1 from public.support_cases x where x.workspace_id=c.workspace_id
            and x.root_case_id=c.id and x.opened_at between r.completed_at and new.verified_at
            and x.opened_at <= r.completed_at + interval '168 hours'))
    )) then raise exception 'immature or contradictory assessment'; end if;
  return new;
end; $$;
create trigger verify_assessment before insert on public.case_assessments
for each row execute function uar_private.check_assessment();

-- Authoritative mutation order: trip, case, offer. The same lock covers new
-- captures and concurrent confirmations for different cases on one trip.
create function uar_private.lock_payment_trip() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if tg_op='UPDATE' and (new.trip_id,new.workspace_id,new.charge_type,new.id) is distinct from
    (old.trip_id,old.workspace_id,old.charge_type,old.id) then raise exception 'immutable payment identity'; end if;
  perform 1 from public.trips where id=new.trip_id and workspace_id=new.workspace_id for update;
  return new;
end; $$;
create trigger payment_lock before insert or update on public.payments
for each row execute function uar_private.lock_payment_trip();

create function uar_private.case_revision() returns trigger language plpgsql set search_path='' as $$
begin
  new.revision := old.revision+1;
  if old.human_intervention then new.human_intervention := true; end if;
  if old.status='closed' and new.status <> old.status then raise exception 'closed case'; end if;
  if old.safety_status in ('suspected','confirmed') and new.safety_status not in ('suspected','confirmed')
    then raise exception 'cannot downgrade safety'; end if;
  return new;
end; $$;
create trigger bump_revision before update on public.support_cases
for each row execute function uar_private.case_revision();

-- New rider input invalidates the previous screen and consent immediately.
create function uar_private.check_message() returns trigger language plpgsql set search_path='' as $$
begin
  if new.sender_type='rider' then
    update public.support_cases set
      status=case when status='awaiting_confirmation' then 'investigating'
                  when status='resolved' then 'reopened' else status end,
      safety_status=case when safety_status='clear' then 'unscreened' else safety_status end
      where workspace_id=new.workspace_id and id=new.case_id and rider_id=new.sender_id and status <> 'closed';
    if not found then raise exception 'invalid rider message'; end if;
    update public.resolutions set status='superseded' where case_id=new.case_id and status='proposed';
  elsif new.sender_type='support_agent' then
    if not exists (select 1 from public.escalations e join public.profiles p on p.id=e.assigned_agent_id
      where e.case_id=new.case_id and e.workspace_id=new.workspace_id and p.id=new.sender_id
        and p.is_active and e.completed_at is null and (e.queue_type='financial' or p.safety_authorized))
      then raise exception 'agent not assigned'; end if;
  end if;
  return new;
end; $$;
create trigger screen_message after insert on public.messages for each row execute function uar_private.check_message();

create function uar_private.check_escalation() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if new.queue_type='safety' and new.assigned_agent_id is not null and not exists (
    select 1 from public.profiles where id=new.assigned_agent_id and workspace_id=new.workspace_id
      and safety_authorized and is_active) then raise exception 'safety permission required'; end if;
  if new.completed_at is null then
    perform 1 from public.trips tr join public.support_cases sc on sc.trip_id=tr.id
      where sc.id=new.case_id and sc.workspace_id=new.workspace_id for update of tr;
    update public.support_cases set
      safety_status=case when new.queue_type='safety' and safety_status <> 'confirmed' then 'suspected' else safety_status end,
      status=case when new.acknowledged_at is not null and new.assigned_agent_id is not null
                  then 'human_review' else 'escalated' end,
      human_intervention=human_intervention or new.acknowledged_at is not null
      where id=new.case_id and workspace_id=new.workspace_id and status <> 'closed'
      and (new.queue_type='safety' or (category <> 'safety' and safety_status='clear'));
    if not found then raise exception 'invalid escalation'; end if;
    update public.resolutions set status='superseded' where case_id=new.case_id and status='proposed';
  end if;
  return new;
end; $$;
create trigger route_escalation before insert or update on public.escalations
for each row execute function uar_private.check_escalation();

-- Private, non-API policy guard. The backend selects the trip-time Git policy.
-- Only the approved v1 identifiers and financial bounds are allowed here.
-- Unknown versions fail closed until migration and configuration agree.
create function uar_private.financial_evidence(c public.support_cases, t public.trips, policy_tag text)
returns jsonb language plpgsql set search_path='' as $$
declare
  paid public.payments;
  n integer;
  rows_snapshot jsonb;
  due bigint;
begin
  if exists (select 1 from public.support_cases other_case
      where other_case.workspace_id=c.workspace_id and other_case.trip_id=t.id
        and (other_case.category='safety' or other_case.safety_status in ('confirmed','suspected'))
        and other_case.status not in ('resolved','closed')) then raise exception 'trip under safety review'; end if;
  if c.status <> 'awaiting_confirmation' or c.safety_status <> 'clear' or c.data_origin <> 'demo'
    or c.trip_id is distinct from t.id or c.rider_id <> t.rider_id or c.workspace_id <> t.workspace_id
    or exists (select 1 from public.escalations where case_id=c.id and completed_at is null)
    then raise exception 'financial processing blocked'; end if;

  select count(*), jsonb_agg(to_jsonb(p) order by p.id)
    into n,rows_snapshot from public.payments p where p.trip_id=t.id;
  if exists (select 1 from public.payments p where p.trip_id=t.id and p.status <> 'settled')
    or exists (select 1 from public.simulated_refunds f join public.payments p on p.id=f.payment_id
               where p.trip_id=t.id)
    then raise exception 'unsettled or already corrected'; end if;
  select * into paid from public.payments where trip_id=t.id order by settled_at desc,id limit 1;
  if not found then raise exception 'no settled evidence'; end if;
  if c.category='duplicate' and policy_tag='DEMO-DUP-V1' then
    if t.status <> 'completed' or n <> 2 or t.fare_paise <= 0 or
      exists (select 1 from public.payments p where p.trip_id=t.id and
        (p.charge_type <> 'fare' or p.amount_paise <> t.fare_paise or
         (p.id <> paid.id and p.settled_at=paid.settled_at)))
      then raise exception 'duplicate evidence not conclusive'; end if;
    due := 0; -- The first capture fully covers the obligation.
  elsif c.category='cancellation' and policy_tag='DEMO-CANCEL-V1' then
    if t.status <> 'cancelled' or n <> 1 or paid.charge_type <> 'cancellation'
      or t.cancelled_by is null or t.cancelled_at is null or t.cancelled_at < t.trip_at
      or (t.cancelled_by='rider' and t.matched_at is null)
      or (t.matched_at is not null and (t.matched_at < t.trip_at or t.cancelled_at < t.matched_at))
      or (t.cancelled_by='platform' and not t.platform_fault_verified)
      or (t.exemption_code is not null and not t.platform_fault_verified)
      then raise exception 'incomplete cancellation evidence'; end if;
    due := case when t.cancelled_by='driver' or t.platform_fault_verified
      or t.cancelled_at <= t.matched_at + interval '120 seconds' then 0 else 5000 end;
  else
    raise exception 'unsupported category or policy version';
  end if;
  if paid.amount_paise <= due then raise exception 'no refundable excess'; end if;
  return jsonb_build_object('trip',to_jsonb(t),'payments',rows_snapshot,
    'payment_id',paid.id,'excess',paid.amount_paise-due,'category',c.category,'policy',policy_tag);
end; $$;

-- Server-only. p_subject is the verified Supabase subject, never request-body identity.
-- Offer versions and evidence are issued from database facts. No LLM amount parameter.
create function public.issue_simulated_offer(p_subject uuid, p_case uuid, p_policy text, p_mode text)
returns uuid language plpgsql security definer set search_path='' set timezone='UTC' as $$
declare
  t public.trips;
  c public.support_cases;
  evidence jsonb;
  offer uuid;
begin
  select tr.* into strict t from public.trips tr join public.support_cases sc on tr.id=sc.trip_id
    where sc.workspace_id=p_subject and sc.id=p_case for update of tr;
  select * into strict c from public.support_cases where id=p_case and workspace_id=p_subject for update;
  if c.status <> 'investigating' or c.safety_status <> 'clear' or c.category not in ('duplicate','cancellation')
    or p_mode not in ('ai_assisted','deterministic','human_assisted') or
    (c.human_intervention and p_mode <> 'human_assisted')
    then raise exception 'case not ready'; end if;
  update public.support_cases set status='awaiting_confirmation' where id=c.id returning * into c;
  evidence := uar_private.financial_evidence(c,t,p_policy);
  insert into public.resolutions(workspace_id,case_id,trip_id,payment_id,version,policy_version,
      rules_version,eligibility,decision_type,decision_mode,reason_code,amount_paise,evidence_snapshot,case_revision)
    values (p_subject,p_case,t.id,(evidence->>'payment_id')::uuid,
      (select coalesce(max(version),0)+1 from public.resolutions where case_id=p_case),p_policy,
      'v1','eligible','refund',p_mode,c.category,(evidence->>'excess')::bigint,evidence,c.revision)
    returning id into offer;
  insert into public.audit_logs(workspace_id,case_id,actor_reference,actor_type,action,result,metadata)
    values (p_subject,p_case,'rules-v1','system','offer_issued','success',
      jsonb_build_object('offer',offer,'policy',p_policy,'amount_paise',evidence->'excess'));
  return offer;
end; $$;

-- Confirm the exact displayed offer through a dedicated authenticated server route.
-- The backend must recheck the effective policy against the current configuration.
create function public.confirm_simulated_refund(p_subject uuid, p_offer uuid, p_version integer,
  p_policy text, p_key uuid, p_consent boolean)
returns uuid language plpgsql security definer set search_path='' set timezone='UTC' as $$
declare
  t public.trips;
  c public.support_cases;
  r public.resolutions;
  actor uuid;
  receipt uuid;
  evidence jsonb;
  stamped timestamptz;
begin
  if p_consent is not true or p_key is null then raise exception 'explicit consent and key required'; end if;
  select id into actor from public.profiles where workspace_id=p_subject and role='rider'
    and is_current and is_active and selectable for share;
  if actor is null then raise exception 'active rider required'; end if;
  select tr.* into t from public.trips tr join public.resolutions o on o.trip_id=tr.id
    where o.id=p_offer and tr.workspace_id=p_subject and tr.rider_id=actor for update of tr;
  if not found then raise exception 'offer not available'; end if;
  select sc.* into strict c from public.support_cases sc join public.resolutions o on o.case_id=sc.id
    where o.id=p_offer and sc.workspace_id=p_subject and sc.rider_id=actor for update of sc;
  select * into strict r from public.resolutions where workspace_id=p_subject and id=p_offer for update;
  if r.version is distinct from p_version or r.policy_version is distinct from p_policy
    or r.decision_type <> 'refund' or r.eligibility <> 'eligible' or r.rules_version <> 'v1'
    then raise exception 'stale or invalid offer'; end if;
  if exists (select 1 from public.simulated_refunds where workspace_id=p_subject and
      idempotency_key=p_key and resolution_id<>p_offer) then raise exception 'key reused'; end if;
  select id into receipt from public.simulated_refunds where resolution_id=p_offer;
  if found then return receipt; end if;
  if r.status <> 'proposed' or r.case_revision <> c.revision then raise exception 'stale offer'; end if;
  evidence := uar_private.financial_evidence(c,t,r.policy_version);
  if evidence <> r.evidence_snapshot or r.amount_paise <> (evidence->>'excess')::bigint
    or r.payment_id <> (evidence->>'payment_id')::uuid then raise exception 'evidence changed'; end if;
  stamped := clock_timestamp();
  receipt := gen_random_uuid();
  insert into public.simulated_refunds(id,workspace_id,refund_ref,resolution_id,payment_id,
      idempotency_key,amount_paise,executed_at)
    values(receipt,p_subject,'SIM-'||receipt,p_offer,r.payment_id,p_key,r.amount_paise,stamped);
  update public.resolutions set status='completed',confirmed_by=actor,confirmed_at=stamped,
    completed_at=stamped where id=p_offer;
  update public.support_cases set status='resolved',resolved_at=stamped where id=c.id;
  insert into public.audit_logs(workspace_id,case_id,actor_reference,actor_type,action,result,correlation_id,metadata)
    values(p_subject,c.id,actor::text,'rider','refund_simulated','success',p_key,
      jsonb_build_object('receipt',receipt,'offer',r.id,'policy',p_policy,'version',r.version,
                         'amount_paise',r.amount_paise,'consent_at',stamped));
  insert into public.analytics_events(workspace_id,case_id,session_key,issue_key,data_origin,event_name,release_version,properties)
    select p_subject,c.id,p_key,c.issue_key,c.data_origin,x,'v1',jsonb_build_object('mode',r.decision_mode)
      from unnest(array['simulation_result','case_resolved']) x;
  return receipt;
end; $$;

-- Guard against accidental service inserts that would invent completed financial decisions.
create function uar_private.guard_resolution() returns trigger language plpgsql set search_path='' as $$
begin
  if tg_op='UPDATE' and old.status='completed' and
    (to_jsonb(old)-array['rating','feedback_at','feedback_invited_at']) is distinct from
    (to_jsonb(new)-array['rating','feedback_at','feedback_invited_at'])
    then raise exception 'completed resolution immutable'; end if;
  if tg_op='UPDATE' and old.status='completed' and old.feedback_at is not null and
    (old.feedback_at,old.feedback_invited_at) is distinct from (new.feedback_at,new.feedback_invited_at)
    then raise exception 'feedback immutable'; end if;
  if tg_op='UPDATE' and old.rating is not null and old.rating is distinct from new.rating
    then raise exception 'already rated'; end if;
  if new.status='completed' and new.decision_type='refund' and not exists
    (select 1 from public.simulated_refunds f where f.resolution_id=new.id)
    then raise exception 'receipt required'; end if;
  return new;
end; $$;
create trigger protect_outcome before insert or update on public.resolutions
for each row execute function uar_private.guard_resolution();

-- A server must reserve every attempted call (including retries) before inference.
-- Limits come from validated server configuration. Missing/zero limits fail closed.
-- Reserve a conservative input + maximum output token bound. No billing fallback.
create function public.reserve_demo_inference(p_subject uuid, p_tokens integer,
  p_workspace_daily integer, p_rpm integer, p_rpd integer, p_tpm integer, p_tpd integer)
returns boolean language plpgsql security definer set search_path='' as $$
declare
  at_time timestamptz;
  allowed boolean;
begin
  if (p_tokens>0 and p_workspace_daily>0 and p_rpm>0 and p_rpd>0 and p_tpm>0 and p_tpd>0) is not true
    or not exists (select 1 from public.profiles where workspace_id=p_subject and is_current)
    then return false; end if;
  perform pg_catalog.pg_advisory_xact_lock(124084,202612);
  at_time := clock_timestamp();
  select count(*) filter(where workspace_id=p_subject)<p_workspace_daily and count(*)<p_rpd
    and count(*) filter(where created_at>at_time-interval '1 minute')<p_rpm
    and coalesce(sum((metadata->>'tokens')::bigint),0)+p_tokens<=p_tpd
    and coalesce(sum((metadata->>'tokens')::bigint) filter(where created_at>at_time-interval '1 minute'),0)+p_tokens<=p_tpm
    into allowed from public.audit_logs
    where action='inference_reserved' and created_at>at_time-interval '24 hours';
  if allowed then
    insert into public.audit_logs(workspace_id,actor_reference,actor_type,action,result,metadata,created_at)
      values(p_subject,'adapter','system','inference_reserved','reserved',jsonb_build_object('tokens',p_tokens),at_time);
  end if;
  return allowed;
end; $$;

-- A client cannot select a persona by changing claims or profile attributes.
-- Only a verified server session can request a switch among seeded personas.
create function public.switch_demo_persona(p_subject uuid, p_persona uuid)
returns void language plpgsql security definer set search_path='' as $$
begin
  perform 1 from public.profiles where workspace_id=p_subject order by id for update;
  if not exists (select 1 from public.profiles where workspace_id=p_subject and id=p_persona
      and selectable and is_active) then raise exception 'persona unavailable'; end if;
  update public.profiles set is_current=false where workspace_id=p_subject and is_current;
  update public.profiles set is_current=true where workspace_id=p_subject and id=p_persona;
  insert into public.audit_logs(workspace_id,actor_reference,actor_type,action,result)
    values (p_subject,p_persona::text,'system','persona_switched','success');
end;
$$;
revoke all on function public.switch_demo_persona(uuid,uuid) from public,anon,authenticated;
grant execute on function public.switch_demo_persona(uuid,uuid) to service_role;

-- No recursive RLS queries. These helpers return only the caller's own access.
create function uar_private.persona(w uuid, wanted text) returns uuid
language sql stable security definer set search_path='' as $$
  select id from public.profiles where workspace_id=w and w=auth.uid()
    and is_current and is_active and role=wanted
$$;
create function uar_private.may_read_case(w uuid, k uuid) returns boolean
language sql stable security definer set search_path='' as $$
  select exists (
    select 1 from public.support_cases c join public.profiles p on p.workspace_id=c.workspace_id
    where c.workspace_id=w and c.id=k and w=auth.uid() and p.is_current and p.is_active and
      (p.id=c.rider_id or (p.role='support_agent' and
        (p.safety_authorized or (c.category<>'safety' and c.safety_status='clear')) and
        exists (select 1 from public.escalations e where e.case_id=k and e.workspace_id=w
          and e.assigned_agent_id=p.id and (e.queue_type='financial' or p.safety_authorized))))
  )
$$;

-- Deny by default, including Supabase default grants. API-only tables with
-- no authenticated policies are intentionally inaccessible to browser clients.
do $permissions$
declare
  rel text;
begin
  foreach rel in array array['profiles','trips','payments','support_cases','messages','resolutions',
    'simulated_refunds','escalations','analytics_events','case_assessments','audit_logs',
    'evaluation_runs','evaluation_results']
  loop
    execute format('alter table public.%I enable row level security',rel);
    execute format('revoke all on public.%I from public, anon, authenticated, service_role',rel);
    execute format('grant select on public.%I to service_role',rel);
  end loop;
end;
$permissions$;
revoke execute on all functions in schema uar_private from public,anon,authenticated,service_role;
grant usage on schema uar_private to authenticated;
grant execute on function uar_private.persona(uuid,text),uar_private.may_read_case(uuid,uuid) to authenticated;
revoke all on function public.issue_simulated_offer(uuid,uuid,text,text),
  public.confirm_simulated_refund(uuid,uuid,integer,text,uuid,boolean),
  public.reserve_demo_inference(uuid,integer,integer,integer,integer,integer,integer)
  from public,anon,authenticated;
grant execute on function public.issue_simulated_offer(uuid,uuid,text,text),
  public.confirm_simulated_refund(uuid,uuid,integer,text,uuid,boolean),
  public.reserve_demo_inference(uuid,integer,integer,integer,integer,integer,integer)
  to service_role;

-- Trusted server/seed privileges. No direct refund DML, no audit rewrites.
grant insert on public.profiles,public.trips,public.payments,public.support_cases,public.messages,
  public.escalations,public.analytics_events,public.audit_logs,public.case_assessments,
  public.evaluation_runs,public.evaluation_results to service_role;
grant update (is_active) on public.profiles to service_role;
grant update (status,settled_at,reversed_at,capture_id,upi_reference) on public.payments to service_role;
grant update (trip_id,category,status,priority,safety_status,clarification_count,human_intervention,resolved_at,closed_at)
  on public.support_cases to service_role;
grant update (assigned_agent_id,status,acknowledged_at,completed_at,delivery_attempts,last_error_code,next_retry_at)
  on public.escalations to service_role;
grant update (status,started_at,completed_at,error_code) on public.evaluation_runs to service_role;
grant update (status,rating,feedback_at,feedback_invited_at) on public.resolutions to service_role;
-- Non-financial dispositions only. Refund offers require the issue RPC.
grant insert (workspace_id,case_id,trip_id,version,policy_version,rules_version,eligibility,
  decision_type,decision_mode,reason_code,amount_paise,case_revision,status,completed_at)
  on public.resolutions to service_role;

-- Narrow column grants avoid exposing assessment labels, safety metadata,
-- private evidence snapshots and internal inference diagnostics.
grant select (id,display_name,role,city,safety_authorized) on public.profiles to authenticated;
grant select on public.trips,public.payments to authenticated;
grant select (id,case_ref,trip_id,category,status,opened_at,resolved_at,closed_at)
  on public.support_cases to authenticated;
grant select (id,case_id,sender_type,message_type,content,response_source,created_at)
  on public.messages to authenticated;
grant select (id,case_id,version,policy_version,decision_type,reason_code,amount_paise,currency,status,completed_at)
  on public.resolutions to authenticated;
grant select (id,resolution_id,refund_ref,amount_paise,currency,executed_at)
  on public.simulated_refunds to authenticated;
grant select on public.escalations to authenticated;
grant select on public.evaluation_runs,public.evaluation_results to authenticated;

create policy own_profile on public.profiles for select to authenticated
  using (workspace_id=(select auth.uid()) and is_current and is_active);
create policy rider_trips on public.trips for select to authenticated
  using (rider_id=uar_private.persona(workspace_id,'rider'));
create policy rider_payments on public.payments for select to authenticated
  using (exists (select 1 from public.trips t where t.id=payments.trip_id));
create policy scoped_cases on public.support_cases for select to authenticated
  using (uar_private.may_read_case(workspace_id,id));
create policy scoped_messages on public.messages for select to authenticated
  using (uar_private.may_read_case(workspace_id,case_id) and
    (visibility='public' or uar_private.persona(workspace_id,'support_agent') is not null));
create policy scoped_decisions on public.resolutions for select to authenticated
  using (uar_private.may_read_case(workspace_id,case_id));
create policy scoped_receipts on public.simulated_refunds for select to authenticated
  using (exists (select 1 from public.resolutions r where r.id=simulated_refunds.resolution_id));
create policy assigned_queue on public.escalations for select to authenticated
  using (assigned_agent_id=uar_private.persona(workspace_id,'support_agent')
    and uar_private.may_read_case(workspace_id,case_id));
create policy admin_runs on public.evaluation_runs for select to authenticated
  using (uar_private.persona(workspace_id,'administrator') is not null);
create policy admin_results on public.evaluation_results for select to authenticated
  using (uar_private.persona(workspace_id,'administrator') is not null);
