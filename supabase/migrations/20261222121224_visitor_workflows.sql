-- Server-only operations for isolated demonstration sessions.
create function public.open_visitor(p_subject uuid, p_role text, p_retire boolean default false)
returns void language plpgsql security definer set search_path='' as $$
declare
  src constant uuid := '12fff3f7-ce51-55c3-9a48-3dcf9ff20bc6';
  w uuid := p_subject;
  rider uuid;
  agent uuid;
  persona uuid;
  t uuid;
  k uuid;
  offer uuid;
  x record;
begin
  if w is null or w=src then raise exception 'invalid subject'; end if;
  perform pg_advisory_xact_lock(hashtextextended(w::text,0));
  if p_retire then
    update public.profiles set is_active=false,is_current=false where workspace_id=w;
    insert into public.audit_logs(workspace_id,actor_reference,actor_type,action,result)
      values(w,'visitor','system','workspace_retired','success');
    return;
  end if;
  if not exists(select from public.profiles where workspace_id=w) then
    perform pg_advisory_xact_lock(124084,202613);
    if (select count(*) from public.audit_logs where action='workspace_provisioned' and created_at>now()-interval '24 hours')>=30
      then raise exception 'workspace limit'; end if;
    insert into public.profiles(workspace_id,display_name,city,role,safety_authorized,selectable,is_current)
    select w,display_name,city,role,safety_authorized,selectable,is_current
      from public.profiles where workspace_id=src and (selectable or id in
        (select rider_id from public.support_cases where workspace_id=src and data_origin='demo'));
    select id into strict agent from public.profiles where workspace_id=w and role='support_agent';
    for x in select c.*,p.display_name,e.queue_type,e.reason_code,e.summary
      from public.support_cases c join public.profiles p on p.id=c.rider_id
      left join public.escalations e on e.case_id=c.id
      where c.workspace_id=src and c.data_origin='demo' order by c.case_ref
    loop
      select id into strict rider from public.profiles where workspace_id=w and display_name=x.display_name;
      insert into public.trips(workspace_id,trip_ref,rider_id,city,pickup,destination,service_type,driver_name,
        vehicle_ref,distance_metres,status,trip_at,matched_at,started_at,completed_at,cancelled_at,cancelled_by,
        platform_fault_verified,exemption_code,fare_paise,fare_components)
      select w,trip_ref,rider,city,pickup,destination,service_type,driver_name,vehicle_ref,distance_metres,
        status,trip_at,matched_at,started_at,completed_at,cancelled_at,cancelled_by,platform_fault_verified,
        exemption_code,fare_paise,fare_components from public.trips where workspace_id=src and id=x.trip_id
      returning id into strict t;
      insert into public.payments(workspace_id,trip_id,charge_type,capture_id,upi_reference,amount_paise,status,
        initiated_at,settled_at,reversed_at)
      select w,t,charge_type,capture_id,upi_reference,amount_paise,status,initiated_at,settled_at,reversed_at
        from public.payments where workspace_id=src and trip_id=x.trip_id;
      insert into public.support_cases(workspace_id,case_ref,rider_id,trip_id,issue_key,category,status,priority)
        values(w,x.case_ref,rider,t,gen_random_uuid()::text,x.category,'investigating',x.priority) returning id into k;
      insert into public.messages(workspace_id,case_id,sender_id,sender_type,message_type,content,response_source)
        select w,k,rider,'rider','complaint',content,'human' from public.messages
        where workspace_id=src and case_id=x.id and sender_type='rider' order by created_at limit 1;
      update public.support_cases set safety_status=x.safety_status where workspace_id=w and id=k;
      if x.queue_type is not null then
        insert into public.escalations(workspace_id,case_id,queue_type,priority,reason_code,summary,
          assigned_agent_id,status,delivery_attempts,acknowledged_at)
        values(w,k,x.queue_type,x.priority,x.reason_code,x.summary,agent,
          case when x.human_intervention then 'in_review' else 'delivered' end,1,
          case when x.human_intervention then now() end);
        insert into public.messages(workspace_id,case_id,sender_id,sender_type,message_type,visibility,content,response_source)
          select w,k,agent,'support_agent','note','internal',content,'human'
          from public.messages where workspace_id=src and case_id=x.id and message_type='note';
      elsif x.case_ref='UAR-84926' then
        offer:=public.issue_simulated_offer(w,k,'DEMO-DUP-V1','deterministic');
        perform public.confirm_simulated_refund(w,offer,1,'DEMO-DUP-V1',k,true);
        insert into public.messages(workspace_id,case_id,sender_type,message_type,content,response_source,created_at)
          values(w,k,'system','receipt','Prior simulation fixture. One duplicate charge was corrected with simulated consent. No further refund is due.','deterministic',clock_timestamp());
      end if;
    end loop;
    if (select count(*) from public.support_cases where workspace_id=w)<>8 then raise exception 'missing scenarios'; end if;
    insert into public.audit_logs(workspace_id,actor_reference,actor_type,action,result)
      values(w,'visitor','system','workspace_provisioned','success');
  end if;
  select id into strict persona from public.profiles where workspace_id=w and role=p_role and selectable and is_active;
  perform public.switch_demo_persona(w,persona);
end $$;

-- Only service_role can execute. Profile retirement requires updating both flags atomically.
create function public.visitor_step(p_subject uuid,p_actor uuid,p_ref text,p_op text,
 p_revision bigint,p_body jsonb default '{}')
returns bigint language plpgsql security invoker set search_path='' as $$
declare
 w uuid:=p_subject;
 a public.profiles;
 c public.support_cases;
 t public.trips;
 r public.resolutions;
 e public.escalations;
 agent uuid;
 rid uuid;
 reply text;
 event text;
 policy text;
 mode text:='deterministic';
 ai boolean:=coalesce((p_body->>'ai')::boolean,false);
 safety boolean;
 q text;
 stamp timestamptz:=clock_timestamp();
begin
 if w is null or w='12fff3f7-ce51-55c3-9a48-3dcf9ff20bc6' then raise exception 'invalid workspace'; end if;
 perform pg_advisory_xact_lock(hashtextextended(w::text,0));
 select * into strict a from public.profiles where workspace_id=w and is_current and is_active and id=p_actor for share;
 select * into strict c from public.support_cases where workspace_id=w and case_ref=p_ref and data_origin='demo';
 select * into strict t from public.trips where workspace_id=w and id=c.trip_id;
 select * into strict c from public.support_cases where workspace_id=w and case_ref=p_ref for update;
 select * into e from public.escalations where case_id=c.id and workspace_id=w and completed_at is null
   order by (queue_type='safety') desc limit 1;
 safety:=c.category='safety' or c.safety_status in ('suspected','confirmed');
 if p_revision is distinct from c.revision and p_op not in ('confirm','safety') then raise exception 'stale'; end if;
 select * into r from public.resolutions where workspace_id=w and case_id=c.id order by version desc limit 1;
 policy:=case when t.status='completed' then 'DEMO-DUP-V1' else 'DEMO-CANCEL-V1' end;
 if a.role='support_agent' and e.assigned_agent_id=a.id and (not safety or a.safety_authorized)
    and p_op in ('acknowledge','recommend','note','disposition') then
   update public.escalations set status='in_review',acknowledged_at=coalesce(acknowledged_at,stamp) where id=e.id;
   if length(p_body->>'note')>0 then
     insert into public.messages(workspace_id,case_id,sender_id,sender_type,message_type,visibility,content,response_source)
       values(w,c.id,a.id,'support_agent','note','internal',p_body->>'note','human');
   end if;
   event:='agent_engaged';
   if p_op in ('recommend','disposition') then
     update public.escalations set status='completed',completed_at=stamp where workspace_id=w and case_id=c.id and completed_at is null;
     if p_op='recommend' then
       if safety then raise exception 'safety'; end if;
       update public.support_cases set status='investigating' where id=c.id;
       mode:='human_assisted';
     else
       reply:=case when safety then 'A safety specialist recorded a simulated review. No emergency services were contacted.'
         else 'A support specialist reviewed your case. No payment adjustment was made.' end;
     end if;
   end if;
 elsif a.role='rider' and a.id=c.rider_id then
   if p_op='confirm' then
     if safety or r.id is distinct from (p_body->>'offer')::uuid then raise exception 'invalid offer'; end if;
     perform public.confirm_simulated_refund(w,r.id,r.version,policy,r.id,true);
     if r.status='completed' then return c.revision; end if;
     update public.resolutions set feedback_invited_at=clock_timestamp() where id=r.id;
     reply:='Simulated correction recorded against the verified excess. No real money moved.';
     event:='feedback_invited';
   elsif p_op='rate' and c.status='resolved' and r.status='completed' and r.rating is null then
     update public.resolutions set rating=(p_body->>'rating')::int,
       feedback_invited_at=coalesce(feedback_invited_at,completed_at),feedback_at=stamp where id=r.id;
     event:='feedback_submitted';
   elsif c.status in ('resolved','closed') and p_op<>'safety' then raise exception 'terminal';
   elsif p_op='decline' and r.status='proposed' and not safety then
     update public.resolutions set status='declined' where id=r.id;
     update public.support_cases set status='resolved',resolved_at=stamp where id=c.id;
     reply:='Offer declined. No correction was applied.';
     event:='offer_answered';
   elsif p_op in ('message','human','safety') then
     insert into public.messages(workspace_id,case_id,sender_id,sender_type,message_type,content,response_source)
       values(w,c.id,a.id,'rider','complaint',p_body->>'text','human');
     event:='support_opened';
     if safety or p_op='safety' then q:='safety';
     elsif e.id is not null or p_op='human' then q:='financial';
     end if;
   elsif p_op in ('offer','explain','safety_route','refer','clarify') and c.safety_status='unscreened' then
     if ai then mode:='ai_assisted'; end if;
     if p_op='safety_route' then q:='safety';
     elsif p_op='refer' or (p_op='clarify' and c.clarification_count>=2) then q:='financial';
     else
       update public.support_cases set status='investigating',safety_status='clear' where id=c.id;
       if p_op='clarify' then
         update public.support_cases set status='awaiting_clarification',clarification_count=clarification_count+1 where id=c.id;
         event:='clarification_requested';
       end if;
       reply:=p_body->>'reply';
     end if;
     insert into public.analytics_events(workspace_id,case_id,issue_key,session_key,data_origin,event_name,properties,release_version)
     select w,c.id,c.issue_key,c.id,'demo',v,p_body-'reply','m4' from unnest(array['intent_assessed',
       case when ai then 'model_completed' else 'support_error' end]) v;
   else raise exception 'invalid operation'; end if;
 else raise exception 'not authorised'; end if;

 if q is not null then
   if q='safety' then
     update public.support_cases set safety_status=case when c.safety_status='confirmed' then 'confirmed' else 'suspected' end,category='safety',priority='critical' where id=c.id;
     reply:='Priority safety review requested. This simulation does not contact emergency services.';
   else
     update public.support_cases set safety_status='clear' where id=c.id;
     reply:='Your case is with the simulated Financial Support Queue.';
   end if;
   if e.queue_type is distinct from q then
     select id into strict agent from public.profiles where workspace_id=w and selectable and is_active
       and role='support_agent' and (q<>'safety' or safety_authorized);
     insert into public.escalations(workspace_id,case_id,queue_type,priority,reason_code,summary,assigned_agent_id,
       status,delivery_attempts)
       values(w,c.id,q,case when q='safety' then 'critical' else 'medium' end,p_op,reply,agent,'delivered',1);
   end if;
   event:='referral_requested';
 elsif p_op in ('offer','recommend') then
   rid:=public.issue_simulated_offer(w,c.id,policy,mode);
   if p_op='recommend' then reply:='Support requested a recheck. The verified excess is ready for your confirmation.'; end if;
   event:='decision_recorded';
 elsif p_op in ('disposition','explain') then
   update public.support_cases set status='resolved',resolved_at=stamp where id=c.id returning * into c;
   insert into public.resolutions(workspace_id,case_id,trip_id,version,policy_version,rules_version,eligibility,
     decision_type,decision_mode,reason_code,amount_paise,case_revision,status,completed_at)
   values(w,c.id,t.id,coalesce(r.version,0)+1,case when not safety then policy end,'v1','ineligible',
     case when p_op='disposition' then 'human_disposition' else 'explanation' end,
     case when p_op='disposition' then 'human_assisted' else mode end,c.category,0,c.revision,'completed',stamp);
   event:='case_resolved';
 end if;
 if reply is not null then
   insert into public.messages(workspace_id,case_id,sender_type,message_type,content,response_source,created_at)
   values(w,c.id,case when ai and q is null then 'ai' else 'system' end,'status',
    case when not ai and p_op in ('offer','clarify','explain','refer','safety_route') then 'AI unavailable. Deterministic support. ' else '' end||reply,
    case when ai and q is null then 'ai' else 'deterministic' end,clock_timestamp());
 end if;
 insert into public.audit_logs(workspace_id,case_id,actor_reference,actor_type,action,result)
   values(w,c.id,a.id::text,a.role,p_op,'success');
 insert into public.analytics_events(workspace_id,case_id,issue_key,session_key,data_origin,event_name,release_version)
   values(w,c.id,c.issue_key,c.id,'demo',coalesce(event,'evidence_checked'),'m4');
 return (select revision from public.support_cases where id=c.id);
end $$;
revoke all on function public.open_visitor(uuid,text,boolean),public.visitor_step(uuid,uuid,text,text,bigint,jsonb)
 from public,anon,authenticated;
grant execute on function public.open_visitor(uuid,text,boolean),public.visitor_step(uuid,uuid,text,text,bigint,jsonb)
 to service_role;
