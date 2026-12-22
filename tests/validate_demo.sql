-- Reference snapshot checks. Impersonation is transaction-local, with no login or writes.
do $checks$
declare
 w constant uuid := '12fff3f7-ce51-55c3-9a48-3dcf9ff20bc6';
begin
 if not exists(select from auth.users where id=w and is_anonymous and banned_until>now()
     and email is null and phone is null and encrypted_password is null)
 or exists(select from public.trips t where workspace_id=w and
   (select sum(value::bigint) from jsonb_each_text(t.fare_components)) is distinct from t.fare_paise)
 or exists(select from public.payments p join public.trips t on p.trip_id=t.id where p.workspace_id=w and
   (p.amount_paise<>case when t.status='completed' then t.fare_paise else 5000 end
    or p.initiated_at<coalesce(t.completed_at,t.cancelled_at)))
 or exists(select from public.support_cases c left join public.resolutions r on r.case_id=c.id
    where c.workspace_id=w and (c.resolved_at is distinct from r.completed_at
      or (c.status='resolved')<>(r.status is not distinct from 'completed')
      or (c.category='safety' and r.decision_type='refund')))
 or exists(select from public.analytics_events a join public.support_cases c on c.id=a.case_id
    where a.workspace_id=w and (a.data_origin<>c.data_origin or a.occurred_at<c.opened_at
      or a.event_name='model_completed' or a.properties ?| array['email','phone','content','complaint','upi_reference']))
 or exists(select from public.case_assessments a left join public.resolutions r on r.id=a.resolution_id
    where a.workspace_id=w and (a.verified_at is distinct from r.completed_at+interval '168 hours'
      or a.assessment_source<>'fixture'))
 or (select count(*) from public.simulated_refunds f join public.resolutions r on r.id=f.resolution_id
     join public.support_cases c on c.id=r.case_id join public.trips t on t.id=c.trip_id
     where f.workspace_id=w and c.case_ref='UAR-84926' and r.confirmed_by=c.rider_id and f.amount_paise=t.fare_paise)<>1
 then raise exception 'Snapshot integrity failure'; end if;
 perform set_config('request.jwt.claim.sub',w::text,true);
 perform set_config('role','authenticated',true);
 if (select count(*) from public.profiles)<>1 or (select count(distinct rider_id) from public.trips)<>1
    or (select count(*) from public.support_cases where case_ref like 'UAR-849%')<>7
    or exists(select from public.messages where message_type='note')
    or exists(select from public.escalations) or (select count(*) from public.simulated_refunds)<>1
    or has_table_privilege(current_user,'public.case_assessments','select')
 then raise exception 'Rider isolation failure'; end if;
 perform set_config('request.jwt.claim.sub',gen_random_uuid()::text,true);
 if exists(select from public.trips) or exists(select from public.payments) or exists(select from public.messages)
    or exists(select from public.support_cases) or exists(select from public.simulated_refunds)
 then raise exception 'Foreign workspace could read data'; end if;
 perform set_config('role','none',true);
end $checks$;

with s as (select '12fff3f7-ce51-55c3-9a48-3dcf9ff20bc6'::uuid as workspace_id)
select
 (select count(*) from public.profiles join s using(workspace_id)) as profiles,
 (select count(*) from public.trips join s using(workspace_id)) as trips,
 (select count(*) from public.payments join s using(workspace_id)) as payments,
 (select count(*) from public.support_cases join s using(workspace_id)) as support_cases,
 (select count(*) from public.messages join s using(workspace_id)) as messages,
 (select count(*) from public.resolutions join s using(workspace_id)) as resolutions,
 (select count(*) from public.simulated_refunds join s using(workspace_id)) as simulated_refunds,
 (select count(*) from public.escalations join s using(workspace_id)) as escalations,
 (select count(*) from public.analytics_events join s using(workspace_id)) as analytics_events,
 (select count(*) from public.case_assessments join s using(workspace_id)) as case_assessments,
 (select count(*) from public.audit_logs join s using(workspace_id)) as audit_logs,
 (select count(*) from public.resolutions join s using(workspace_id) where rating is not null) ratings,
 (select count(*) from public.case_assessments join s using(workspace_id) where eligibility='eligible') eligible,
 (select count(*) from public.case_assessments join s using(workspace_id) where verified_at is not null) mature,
 (select count(*) from public.case_assessments join s using(workspace_id) where repeat_status='confirmed') repeats,
 (select count(*) from public.evaluation_runs) runs,
 (select count(*) from public.evaluation_results) results;
