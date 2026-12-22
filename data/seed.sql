-- Render through generate.py. Dedicated synthetic reference only. One atomic statement.
do $seed$
declare
 w constant uuid := '@workspace@';
 digest constant text := '@hash@';
 src constant jsonb := '@payload@';
 x record;
 offer uuid;
 receipt uuid;
 answer text;
begin
 perform pg_advisory_xact_lock(hashtext('uar-demo-v1'));
 if exists(select from auth.users where id=w) then
   if not exists(select from public.audit_logs where workspace_id=w and action='demo_seeded'
       and metadata->>'digest'=digest) or not exists(select from auth.users where id=w
       and is_anonymous and banned_until > now()) then
     raise exception 'Reference identity or seed mismatch';
   end if;
 else
   if exists(select from public.profiles) then raise exception 'Expected pristine demo project'; end if;
   -- No credentials, sessions, email, external identity or visitor access.
   insert into auth.users(id,is_anonymous,banned_until,created_at,updated_at)
   values(w,true,'9999-12-31 00:00:00+00',now(),now());
   insert into public.profiles(id,workspace_id,display_name,city,role,safety_authorized,selectable,is_current,created_at)
   select id,w,display_name,city,role,safety_authorized,selectable,is_current,'2026-10-01 00:00+00'
   from jsonb_populate_recordset(null::public.profiles,src->'people');

   insert into public.trips(id,workspace_id,trip_ref,rider_id,city,pickup,destination,service_type,driver_name,
     vehicle_ref,distance_metres,status,trip_at,matched_at,started_at,completed_at,cancelled_at,cancelled_by,fare_paise,fare_components)
   select id,w,trip_ref,rider_id,city,pickup,destination,service_type,driver_name,vehicle_ref,distance_metres,
     status,trip_at,matched_at,started_at,completed_at,cancelled_at,cancelled_by,fare_paise,fare_components
   from jsonb_populate_recordset(null::public.trips,src->'trips');

   insert into public.payments(id,workspace_id,trip_id,charge_type,capture_id,upi_reference,status,amount_paise,
     initiated_at,settled_at,reversed_at)
   select id,w,trip_id,charge_type,capture_id,upi_reference,status,amount_paise,initiated_at,settled_at,reversed_at
   from jsonb_populate_recordset(null::public.payments,src->'payments');

   for x in select * from jsonb_to_recordset(src->'cases') as f(id uuid,ref text,rider uuid,trip uuid,
     root uuid,issue text,kind text,category text,opened timestamptz,ack timestamptz,done timestamptz,
     queue text,rating int,policy text,scenario int,complaint text,agent uuid) order by opened
   loop
     insert into public.support_cases(id,workspace_id,case_ref,rider_id,trip_id,root_case_id,issue_key,
       category,status,priority,data_origin,opened_at)
     values(x.id,w,x.ref,x.rider,x.trip,x.root,x.issue,x.category,'investigating',
       case when x.queue='safety' then 'critical' else 'medium' end,
       case when x.scenario=0 then 'historical' else 'demo' end,x.opened);
     insert into public.messages(workspace_id,case_id,sender_id,sender_type,message_type,content,response_source,created_at)
     values(w,x.id,x.rider,'rider','complaint',x.complaint,'human',x.opened);
     update public.support_cases set safety_status=case when x.category='safety' then 'suspected' else 'clear' end,
       human_intervention=x.ack is not null,
       status=case when x.done is not null then 'resolved' when x.kind='ambiguous' then 'awaiting_clarification'
                   else 'investigating' end, resolved_at=x.done,
       clarification_count=case when x.kind='ambiguous' then 1 else 0 end where id=x.id and workspace_id=w;
     if x.queue is not null then
       insert into public.escalations(workspace_id,case_id,queue_type,priority,reason_code,summary,assigned_agent_id,
         status,delivery_attempts,created_at,acknowledged_at,completed_at)
       values(w,x.id,x.queue,case when x.queue='safety' then 'critical' else 'medium' end,
         case when x.scenario=8 then 'human_requested' when x.root is not null then 'repeat' else x.kind end,
         case when x.queue='safety' then 'Safety concern reported. Review privately.'
              else 'Review requested for '||x.category||' case '||x.ref end,x.agent,
         case when x.done is not null then 'completed' when x.ack is not null then 'in_review' else 'delivered' end,
         1,x.opened+interval '3 seconds',x.ack,x.done);
     end if;
     if x.scenario=8 then
       insert into public.messages(workspace_id,case_id,sender_id,sender_type,message_type,visibility,content,response_source,created_at)
       values(w,x.id,x.agent,'support_agent','note','internal','Reconcile both captures before responding.','human',x.ack);
     end if;
     if x.done is not null then
       insert into public.resolutions(workspace_id,case_id,trip_id,version,policy_version,rules_version,eligibility,
         decision_type,decision_mode,reason_code,amount_paise,case_revision,status,completed_at,rating,
         feedback_invited_at,feedback_at,created_at)
       select w,x.id,x.trip,1,x.policy,'fixture-v1',case when x.queue is null then 'ineligible' else 'review' end,
         case when x.queue is not null then 'human_disposition' when x.kind='valid_fee' then 'no_refund' else 'explanation' end,
         case when x.queue is null then 'deterministic' else 'human_assisted' end,x.kind,0,revision,'completed',
         x.done,x.rating,x.done,case when x.rating is not null then x.done+interval '45 seconds' end,x.done
       from public.support_cases where id=x.id;
     end if;
     answer := case
       when x.queue='safety' then 'A simulated safety review has been requested. No emergency services were contacted.'
       when x.queue is not null and x.done is null then 'Your case is with the simulated support team.'
       when x.kind='valid_fee' then 'Cancellation was more than 120 seconds after matching. The INR 50 demo fee applies.'
       when x.kind='pending' then 'One payment is pending. Only one debit has settled.'
       when x.kind='single' then 'Only one payment settled for this trip.'
       when x.kind='reversed' then 'One payment was reversed. Only one settled charge remains.'
       when x.kind='ambiguous' then 'Which charge or trip would you like to check?'
       when x.kind='unsupported' then 'Support reviewed this request outside the payment dispute workflow.'
       else 'We are checking your trip and payment records.' end;
     insert into public.messages(workspace_id,case_id,sender_type,message_type,content,response_source,created_at)
     values(w,x.id,'system','status',answer,'deterministic',
       case when x.queue='safety' then x.opened+interval '3 seconds' else coalesce(x.done,x.opened+interval '4 seconds') end);
   end loop;

   insert into public.case_assessments(workspace_id,case_id,resolution_id,rider_id,issue_key,assessment_version,
     rubric_version,assessment_source,eligibility,reason_code,correctness,human_intervention,repeat_status,
     repeat_case_id,verified_at,created_at)
   select w,c.id,r.id,c.rider_id,c.issue_key,1,'scope-v1','fixture',
     case when f.eligible then 'eligible' else 'ineligible' end,c.category,
     case when r.id is null then 'unverified' else 'correct' end,c.human_intervention,
     case when f.repeated then 'confirmed' when r.id is null then 'pending' else 'none' end,
     f.repeat_id,r.completed_at+interval '168 hours',coalesce(r.completed_at+interval '168 hours',c.opened_at)
   from jsonb_to_recordset(src->'cases') f(id uuid,eligible boolean,repeated boolean,repeat_id uuid)
   join public.support_cases c on c.id=f.id left join public.resolutions r on r.case_id=c.id
   where c.workspace_id=w and c.root_case_id is null and c.data_origin='historical';

   insert into public.analytics_events(workspace_id,case_id,session_key,issue_key,data_origin,event_name,
       properties,release_version,occurred_at)
   select w,c.id,c.id,c.issue_key,c.data_origin,v.name,
     jsonb_strip_nulls(jsonb_build_object('fixture',true,'category',c.category,'queue',e.queue_type,
       'mode',r.decision_mode,'policy',f.policy,'rating',case when v.name='feedback_submitted' then r.rating end,
       'eligibility',case when v.name='eligibility_labelled' then a.eligibility end,
       'correctness',case when v.name='quality_reviewed' then a.correctness end)),
     'uar-demo-v1',v.at_time
   from public.support_cases c join jsonb_to_recordset(src->'cases') f(id uuid,policy text) on f.id=c.id
   left join public.resolutions r on r.case_id=c.id left join public.escalations e on e.case_id=c.id
   left join public.case_assessments a on a.case_id=c.id
   cross join lateral (values
     ('support_opened',c.opened_at),('case_created',c.opened_at),('intent_assessed',c.opened_at+interval '1 second'),
     ('evidence_checked',case when f.policy is not null then c.opened_at+interval '2 seconds' end),
     ('clarification_requested',case when c.clarification_count>0 then c.opened_at+interval '4 seconds' end),
     ('referral_requested',e.created_at),('referral_accepted',e.created_at),('agent_engaged',e.acknowledged_at),
     ('decision_recorded',r.created_at),('case_resolved',r.completed_at),('feedback_invited',r.feedback_invited_at),
     ('feedback_submitted',r.feedback_at),('eligibility_labelled',a.created_at),('quality_reviewed',a.verified_at),
     ('repeat_linked',case when c.root_case_id is not null then c.opened_at end)
   ) v(name,at_time) where c.workspace_id=w and v.at_time is not null;

   -- D07 is the only pre-confirmed simulation. Exercise the same restricted operations as the server.
   perform set_config('role','service_role',true);
   select * into strict x from public.support_cases where workspace_id=w and case_ref='UAR-84926';
   offer := public.issue_simulated_offer(w,x.id,'DEMO-DUP-V1','deterministic');
   insert into public.analytics_events(workspace_id,case_id,session_key,issue_key,data_origin,event_name,
     properties,release_version,occurred_at)
   select w,x.id,x.id,x.issue_key,'demo',name,
     case when name='offer_answered' then '{"fixture":true,"answer":"confirmed"}'::jsonb
          else '{"fixture":true}'::jsonb end,'uar-demo-v1',now()
   from unnest(array['decision_recorded','offer_viewed','offer_answered']) name;
   receipt := public.confirm_simulated_refund(w,offer,1,'DEMO-DUP-V1',x.id,true);
   if public.confirm_simulated_refund(w,offer,1,'DEMO-DUP-V1',x.id,true) is distinct from receipt then
     raise exception 'Replay returned a different receipt';
   end if;
   insert into public.audit_logs(workspace_id,actor_reference,actor_type,action,result,metadata)
   values(w,'uar-demo-v1','system','demo_seeded','success',jsonb_build_object('digest',digest));
   perform set_config('role','none',true);
 end if;
 if (select count(*) from public.profiles where workspace_id=w)<>24
 or (select count(*) from public.trips where workspace_id=w)<>200
 or (select count(*) from public.payments where workspace_id=w)<>@payments@
 or (select count(*) from public.support_cases where workspace_id=w)<>108
 or (select count(*) from public.case_assessments where workspace_id=w)<>96
 or (select count(*) from public.simulated_refunds where workspace_id=w)<>1
 or exists(select from public.support_cases c left join public.escalations e on e.case_id=c.id
   where c.workspace_id=w and c.category='safety' and (e.queue_type is distinct from 'safety'
     or c.safety_status='clear' or (c.status='resolved' and not c.human_intervention)))
 then raise exception 'Incomplete reference snapshot'; end if;
end $seed$;
select 'verified' as seed_status;
