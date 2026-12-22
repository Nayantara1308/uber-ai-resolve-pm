-- uber-ai-resolve-pm | run only on a disposable migrated Supabase database
-- As postgres via psql -X -v ON_ERROR_STOP=1 -f tests/database_foundation.sql
-- No external services, persistent changes or pre-existing user data needed.
begin;
set local timezone='UTC';
create function pg_temp.uid(n integer) returns uuid language sql immutable as $$
  select ('00000000-0000-4000-8000-'||lpad(n::text,12,'0'))::uuid
$$;
create function pg_temp.expect(ok boolean, label text) returns void language plpgsql as $$
begin
  if ok is not true then raise exception 'FAIL: %',label; end if;
end; $$;
-- Check the expected SQLSTATE, so a missing object or syntax error cannot pass.
create function pg_temp.reject(stmt text, expected text, why text default null)
returns void language plpgsql as $$
begin
  begin
    execute stmt;
  exception when others then
    if sqlstate=expected and (why is null or sqlerrm=why) then return; end if;
    raise;
  end;
  raise exception 'Unexpectedly accepted: %',stmt;
end; $$;

do $schema$
declare rel text;
begin
  foreach rel in array array['profiles','trips','payments','support_cases','messages','resolutions',
    'simulated_refunds','escalations','analytics_events','case_assessments','audit_logs',
    'evaluation_runs','evaluation_results']
  loop
    perform pg_temp.expect((select c.relrowsecurity and exists(select 1 from pg_constraint p
      where p.conrelid=c.oid and p.contype='p') from pg_class c where c.oid=('public.'||rel)::regclass),rel);
    perform pg_temp.expect(not has_any_column_privilege('authenticated','public.'||rel,'INSERT,UPDATE')
      and not has_table_privilege('authenticated','public.'||rel,'DELETE,TRUNCATE')
      and not has_any_column_privilege('anon','public.'||rel,'SELECT'),rel||' grants');
  end loop;
end;
$schema$;

insert into auth.users(id) values(pg_temp.uid(1)),(pg_temp.uid(2));
insert into public.profiles(id,workspace_id,display_name,city,role,selectable,is_current,safety_authorized)
select pg_temp.uid(n),pg_temp.uid(w),'Synthetic '||n,'Bengaluru',r,true,active,safe
from (values (11,1,'rider',true,false),(12,1,'rider',false,false),
 (13,1,'support_agent',false,false),(14,1,'administrator',false,false),
 (15,1,'support_agent',false,true),(21,2,'rider',true,false)) f(n,w,r,active,safe);

insert into public.trips(id,workspace_id,trip_ref,rider_id,city,pickup,destination,service_type,status,
 trip_at,matched_at,cancelled_at,cancelled_by,fare_paise)
select pg_temp.uid(n),pg_temp.uid(w),ref,pg_temp.uid(r),'Bengaluru','Koramangala','Indiranagar','Go',
 case when elapsed is null then 'completed' else 'cancelled' end,
 '2026-01-01 10:00Z'::timestamptz,'2026-01-01 10:01Z'::timestamptz,
 '2026-01-01 10:01Z'::timestamptz + elapsed * interval '1 second',
 case when elapsed is not null then 'rider' end,34200
from (values (31,1,'T1',11,null::integer),(32,1,'T2',12,null),(33,2,'T1',21,null),
 (34,1,'T4',11,120),(35,1,'T5',11,121),(36,1,'T6',11,null),(37,1,'T7',11,null)) v(n,w,ref,r,elapsed);

insert into public.payments(id,workspace_id,trip_id,charge_type,capture_id,amount_paise,status,initiated_at,settled_at)
select pg_temp.uid(n),pg_temp.uid(w),pg_temp.uid(t),case when t in (34,35) then 'cancellation' else 'fare' end,
 cap,amt,case when n=49 then 'pending' else 'settled' end, '2026-01-01 10:10Z'::timestamptz,
 case when n<>49 then '2026-01-01 10:20Z'::timestamptz+n*interval '1 minute' end
from (values (41,1,31,'A',34200),(42,1,31,'B',34200),(43,2,33,'A',34200),
 (44,1,34,'C',5000),(45,1,35,'D',5000),(46,1,36,'E',34200),(47,1,36,'F',34200),
 (48,1,37,'G',34200),(49,1,37,null,34200)) v(n,w,t,cap,amt);

insert into public.support_cases(id,workspace_id,case_ref,rider_id,trip_id,issue_key,category,status,safety_status)
select pg_temp.uid(n),pg_temp.uid(w),ref,pg_temp.uid(r),pg_temp.uid(t),ref,
 case when t in (34,35) then 'cancellation' else 'duplicate' end,'investigating','clear'
from (values (51,1,'C1',11,31),(52,1,'C2',12,32),(53,2,'C1',21,33),(54,1,'C4',11,34),
 (55,1,'C5',11,35),(56,1,'C6',11,36),(57,1,'C7',11,37),(58,1,'C8',11,31)) v(n,w,ref,r,t);

select pg_temp.reject($q$update public.payments set amount_paise=-1 where id=pg_temp.uid(41)$q$,'23514');
select pg_temp.reject($q$update public.payments set amount_paise=0 where id=pg_temp.uid(41)$q$,'23514');
select pg_temp.reject($q$update public.payments set capture_id='A' where id=pg_temp.uid(42)$q$,'23505');
select pg_temp.reject($q$update public.support_cases set trip_id=pg_temp.uid(32) where id=pg_temp.uid(51)$q$,'23503');
select pg_temp.reject($q$update public.support_cases set trip_id=pg_temp.uid(33) where id=pg_temp.uid(51)$q$,'23503');
select pg_temp.reject($q$update public.support_cases set clarification_count=3 where id=pg_temp.uid(51)$q$,'23514');
set local role anon;
select pg_temp.reject($q$select public.switch_demo_persona(null,null)$q$,'42501');
reset role;
select pg_temp.reject($q$update public.profiles set is_current=true where id=pg_temp.uid(12)$q$,'23505');
insert into public.messages(workspace_id,case_id,sender_type,message_type,visibility,response_source,content)
 values(pg_temp.uid(1),pg_temp.uid(52),'system','note','internal','system','Internal only');

select set_config('request.jwt.claim.sub',pg_temp.uid(1)::text,true);
select set_config('request.jwt.claims',json_build_object('sub',pg_temp.uid(1),'role','authenticated')::text,true);
set local role authenticated;
select pg_temp.expect((select count(id)=5 from public.trips),'only owned trips visible');
select pg_temp.expect(not exists(select id from public.payments where id=pg_temp.uid(43)),'cross-workspace payment');
select pg_temp.expect(not exists(select id from public.support_cases where id in (pg_temp.uid(52),pg_temp.uid(53))),'foreign cases');
select pg_temp.reject($q$select public.switch_demo_persona(null,null)$q$,'42501');
select pg_temp.reject($q$update public.profiles set role='administrator'$q$,'42501');
select pg_temp.reject($q$insert into public.simulated_refunds default values$q$,'42501');
select pg_temp.reject($q$select * from public.audit_logs$q$,'42501');
select pg_temp.reject($q$select public.confirm_simulated_refund(null,null,1,'DEMO-DUP-V1',null,true)$q$,'42501');
select pg_temp.reject($q$select public.issue_simulated_offer(null,null,null,null)$q$,'42501');
reset role;

-- Test transient role changes inside rollback-only fixtures.
create function pg_temp.switch_to_persona(n integer) returns void language plpgsql as $$
begin
  perform public.switch_demo_persona(pg_temp.uid(1),pg_temp.uid(n));
end; $$;
select pg_temp.reject('select pg_temp.switch_to_persona(21)','P0001','persona unavailable');
select pg_temp.switch_to_persona(12);
set local role authenticated;
select pg_temp.expect(not exists(select id from public.messages),'internal note hidden from owner');
reset role;
insert into public.escalations(workspace_id,case_id,queue_type,priority,reason_code,summary,assigned_agent_id)
values(pg_temp.uid(1),pg_temp.uid(52),'financial','high','requested','Synthetic request',pg_temp.uid(13));
select pg_temp.switch_to_persona(13);
set local role authenticated;
select pg_temp.expect((select count(id)=1 from public.support_cases),'only assigned case visible');
select pg_temp.expect((select count(id)=1 from public.messages),'assigned agent can read notes');
select pg_temp.expect(not exists(select id from public.trips),'no broad trip access for agents');
reset role;
select pg_temp.switch_to_persona(14);
set local role authenticated;
select pg_temp.expect(not exists(select id from public.support_cases),'administrator has no raw cases');
reset role;
select pg_temp.switch_to_persona(11);

-- Issue from the service role and use real database values in all subsequent assertions.
set local role service_role;
select pg_temp.expect(public.reserve_demo_inference(pg_temp.uid(1),100,1,10,100,1000,10000),'first reservation');
select pg_temp.expect(not public.reserve_demo_inference(pg_temp.uid(1),100,1,10,100,1000,10000),'session cap');
select pg_temp.expect(not public.reserve_demo_inference(pg_temp.uid(2),100,2,1,100,1000,10000),'global cap');
select pg_temp.expect(not public.reserve_demo_inference(pg_temp.uid(2),100,2,10,100,0,10000),'missing budget');
select pg_temp.reject($q$insert into public.simulated_refunds default values$q$,'42501');
select pg_temp.reject($q$select public.issue_simulated_offer(pg_temp.uid(1),pg_temp.uid(57),'DEMO-DUP-V1','ai_assisted')$q$,
 'P0001','unsettled or already corrected');
select pg_temp.reject($q$select public.issue_simulated_offer(pg_temp.uid(1),pg_temp.uid(55),'DEMO-CANCEL-V1','ai_assisted')$q$,
 'P0001','no refundable excess');
select public.issue_simulated_offer(pg_temp.uid(1),pg_temp.uid(54),'DEMO-CANCEL-V1','ai_assisted');
select pg_temp.expect((select amount_paise=5000 from public.resolutions where case_id=pg_temp.uid(54)),'120 seconds inclusive');
select public.issue_simulated_offer(pg_temp.uid(1),pg_temp.uid(51),'DEMO-DUP-V1','ai_assisted');
select public.issue_simulated_offer(pg_temp.uid(1),pg_temp.uid(58),'DEMO-DUP-V1','ai_assisted');
select public.issue_simulated_offer(pg_temp.uid(1),pg_temp.uid(56),'DEMO-DUP-V1','ai_assisted');
reset role;

create function pg_temp.confirm_offer(n integer, version_no integer, consent boolean, key_no integer, subject_no integer default 1)
returns uuid language sql as $$
  select public.confirm_simulated_refund(pg_temp.uid(subject_no),id,version_no,policy_version,pg_temp.uid(key_no),consent)
    from public.resolutions where case_id=pg_temp.uid(n)
$$;
select pg_temp.reject('select pg_temp.confirm_offer(51,1,false,70)','P0001','explicit consent and key required');
select pg_temp.reject('select pg_temp.confirm_offer(51,2,true,70)','P0001','stale or invalid offer');
select pg_temp.reject('select pg_temp.confirm_offer(51,1,true,70,2)','P0001','offer not available');
select pg_temp.switch_to_persona(13);
select pg_temp.reject('select pg_temp.confirm_offer(51,1,true,70)','P0001','active rider required');
select pg_temp.switch_to_persona(12);
select pg_temp.reject('select pg_temp.confirm_offer(51,1,true,70)','P0001','offer not available');
select pg_temp.switch_to_persona(11);
update public.payments set upi_reference='CHANGED' where id=pg_temp.uid(44);
select pg_temp.reject('select pg_temp.confirm_offer(54,1,true,71)','P0001','evidence changed');
select pg_temp.reject($q$insert into public.escalations(workspace_id,case_id,queue_type,priority,reason_code,summary,assigned_agent_id)
 values(pg_temp.uid(1),pg_temp.uid(56),'safety','critical','risk','Simulated',pg_temp.uid(13))$q$,
 'P0001','safety permission required');
insert into public.escalations(workspace_id,case_id,queue_type,priority,reason_code,summary,assigned_agent_id)
 values(pg_temp.uid(1),pg_temp.uid(56),'safety','critical','risk','Simulated',pg_temp.uid(15));
select pg_temp.reject('select pg_temp.confirm_offer(56,1,true,72)','P0001','stale offer');
select pg_temp.expect((select status='escalated' and safety_status='suspected' from public.support_cases where id=pg_temp.uid(56)),'safety freeze');

-- Fault injection is local to this transaction.
create function pg_temp.fail_audit() returns trigger language plpgsql as $$
begin raise exception 'audit unavailable'; end; $$;
create trigger test_audit_outage before insert on public.audit_logs for each row execute function pg_temp.fail_audit();
select pg_temp.reject('select pg_temp.confirm_offer(51,1,true,70)','P0001','audit unavailable');
select pg_temp.expect(not exists(select 1 from public.simulated_refunds where workspace_id=pg_temp.uid(1)),'atomic rollback');
drop trigger test_audit_outage on public.audit_logs;
set local role service_role;
select pg_temp.confirm_offer(51,1,true,70);
select pg_temp.expect(pg_temp.confirm_offer(51,1,true,70)=pg_temp.confirm_offer(51,1,true,79),'same receipt after retries');
select pg_temp.reject('select pg_temp.confirm_offer(58,1,true,73)','P0001','unsettled or already corrected');
select pg_temp.expect((select count(*)=1 and sum(amount_paise)=34200 from public.simulated_refunds where workspace_id=pg_temp.uid(1)),'single INR 342 refund');
select pg_temp.expect((select count(*)=1 from public.audit_logs where case_id=pg_temp.uid(51) and action='refund_simulated'),'one audit');
select pg_temp.expect((select status='resolved' from public.support_cases where id=pg_temp.uid(51)),'resolved atomically');
select pg_temp.reject($q$insert into public.case_assessments(workspace_id,case_id,resolution_id,rider_id,issue_key,
 assessment_version,rubric_version,assessment_source,eligibility,reason_code,correctness,human_intervention,repeat_status,verified_at)
 select workspace_id,case_id,id,pg_temp.uid(11),'C1',1,'v1','fixture','eligible','duplicate','correct',false,'none',clock_timestamp()
 from public.resolutions where case_id=pg_temp.uid(51)$q$,'P0001','immature or contradictory assessment');
reset role;
rollback;
