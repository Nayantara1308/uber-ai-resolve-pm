-- One submission per rider and client request. The existing partial unique
-- root index backs replay detection. No new browser grants or policy changes.
create function public.report_issue(p_subject uuid,p_actor uuid,p_trip text,
  p_request uuid,p_text text,p_route text)
returns jsonb language plpgsql security invoker set search_path='' as $$
declare
  w uuid := p_subject;
  key_text text := 'report:' || p_request::text;
  t uuid;
  c public.support_cases;
  ref text;
begin
  if w is null or w='12fff3f7-ce51-55c3-9a48-3dcf9ff20bc6' or p_request is null
     or coalesce(length(btrim(p_text)),0) not between 1 and 800
     or coalesce(p_route,'') not in ('message','safety','human')
  then raise exception 'invalid report'; end if;
  perform pg_advisory_xact_lock(hashtextextended(w::text,0));
  select tr.id into strict t from public.trips tr join public.profiles a
    on a.workspace_id=tr.workspace_id and a.id=tr.rider_id
    where tr.workspace_id=w and tr.trip_ref=p_trip and a.id=p_actor
      and a.role='rider' and a.is_active and a.is_current and a.selectable
    for share of a;
  select * into c from public.support_cases where workspace_id=w
    and rider_id=p_actor and issue_key=key_text and root_case_id is null;
  if found then
    if c.trip_id is distinct from t or p_text is distinct from
      (select content from public.messages where workspace_id=w and case_id=c.id
       and sender_type='rider' order by created_at,id limit 1)
    then raise exception 'submission changed'; end if;
    return jsonb_build_object('ref',c.case_ref,'created',false);
  end if;
  -- Serialize allocation with visitor_step and keep the existing five-digit format.
  select 'UAR-' || n::text into strict ref from generate_series(10000,
    least(99999,10000+(select count(*)::int from public.support_cases where workspace_id=w))) n
    where not exists (select from public.support_cases where workspace_id=w
                      and case_ref='UAR-' || n::text) order by n limit 1;
  insert into public.support_cases(workspace_id,case_ref,rider_id,trip_id,issue_key,category,status)
    values(w,ref,p_actor,t,key_text,'ambiguous','investigating') returning * into c;
  perform public.visitor_step(w,p_actor,ref,p_route,c.revision,jsonb_build_object('text',p_text));
  insert into public.audit_logs(workspace_id,case_id,actor_reference,actor_type,action,result)
    values(w,c.id,p_actor::text,'rider','case_created','success');
  return jsonb_build_object('ref',ref,'created',true);
end $$;

-- Record the topic and apply the existing evidence/consent workflow together.
-- The revision check precedes the update because that update bumps revision.
create function public.assess_report(p_subject uuid,p_actor uuid,p_ref text,
  p_revision bigint,p_category text,p_op text,p_body jsonb)
returns bigint language plpgsql security invoker set search_path='' as $$
declare
  rev bigint;
begin
  if coalesce(p_op,'') not in ('offer','explain','refer','clarify','safety_route')
    or (p_category='safety' and p_op<>'safety_route')
  then raise exception 'invalid assessment'; end if;
  perform pg_advisory_xact_lock(hashtextextended(p_subject::text,0));
  update public.support_cases set category=p_category
    where workspace_id=p_subject and rider_id=p_actor and case_ref=p_ref
      and issue_key like 'report:%' and revision=p_revision and safety_status='unscreened'
      and category<>'safety' and status in ('investigating','awaiting_clarification')
    returning revision into strict rev;
  return public.visitor_step(p_subject,p_actor,p_ref,p_op,rev,p_body);
end $$;

revoke all on function public.report_issue(uuid,uuid,text,uuid,text,text),
  public.assess_report(uuid,uuid,text,bigint,text,text,jsonb) from public,anon,authenticated;
grant execute on function public.report_issue(uuid,uuid,text,uuid,text,text),
  public.assess_report(uuid,uuid,text,bigint,text,text,jsonb) to service_role;
