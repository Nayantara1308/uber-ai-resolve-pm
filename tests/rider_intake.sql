-- Disposable database only, after migrations and M3 reference. No provider calls.
begin;
do $test$
declare
  w uuid:=gen_random_uuid(); a uuid; req uuid:=gen_random_uuid();
  first_ref text; second_ref text; urgent text; rev bigint; offer1 uuid; offer2 uuid;
  trip text:='TRIP-BLR-9042'; complaint text:='I paid twice for this trip';
begin
  insert into auth.users(id) values(w);
  perform set_config('role','service_role',true);
  perform public.open_visitor(w,'rider');
  select id into strict a from public.profiles where workspace_id=w and is_current;
  if has_function_privilege('authenticated','public.report_issue(uuid,uuid,text,uuid,text,text)','execute')
     or has_function_privilege('anon','public.assess_report(uuid,uuid,text,bigint,text,text,jsonb)','execute')
  then raise exception 'unexpected client privilege'; end if;
  begin
    perform public.report_issue(w,a,'TRIP-PNQ-4201',req,complaint,'message');
    raise exception 'accepted foreign trip';
  exception when no_data_found then null; end;
  first_ref:=public.report_issue(w,a,trip,req,complaint,'message')->>'ref';
  if public.report_issue(w,a,trip,req,complaint,'message') <>
     jsonb_build_object('ref',first_ref,'created',false) then raise exception 'retry'; end if;
  begin
    perform public.report_issue(w,a,trip,req,'changed','message');
    raise exception 'reused key';
  exception when raise_exception then if sqlerrm<>'submission changed' then raise; end if; end;
  if (select count(*) from public.support_cases where workspace_id=w)<>9 or
    (select count(*) from public.messages m join public.support_cases c on c.id=m.case_id
      where c.workspace_id=w and c.case_ref=first_ref and m.content=complaint and m.sender_id=a)<>1
    then raise exception 'case or message persistence'; end if;
  second_ref:=public.report_issue(w,a,trip,gen_random_uuid(),complaint,'message')->>'ref';
  select revision into strict rev from public.support_cases where workspace_id=w and case_ref=first_ref;
  rev:=public.assess_report(w,a,first_ref,rev,'duplicate','offer','{"reply":"Verified"}');
  select r.id into strict offer1 from public.resolutions r join public.support_cases c on c.id=r.case_id
    where c.workspace_id=w and c.case_ref=first_ref;
  select revision into strict rev from public.support_cases where workspace_id=w and case_ref=second_ref;
  perform public.assess_report(w,a,second_ref,rev,'duplicate','offer','{"reply":"Verified"}');
  select r.id into strict offer2 from public.resolutions r join public.support_cases c on c.id=r.case_id
    where c.workspace_id=w and c.case_ref=second_ref;
  rev:=public.visitor_step(w,a,first_ref,'confirm',0,jsonb_build_object('offer',offer1));
  perform public.visitor_step(w,a,first_ref,'rate',rev,'{"rating":5}');
  begin
    perform public.visitor_step(w,a,second_ref,'confirm',0,jsonb_build_object('offer',offer2));
    raise exception 'second refund allowed';
  exception when raise_exception then
    if sqlerrm<>'unsettled or already corrected' then raise; end if;
  end;
  if (select count(*) from public.simulated_refunds where workspace_id=w)<>2
     or not exists(select from public.resolutions where id=offer1 and rating=5)
    then raise exception 'expected fixture plus one refund and feedback'; end if;
  trip:='TRIP-BLR-4197';
  first_ref:=public.report_issue(w,a,trip,gen_random_uuid(),'Please check my fare','message')->>'ref';
  select revision into strict rev from public.support_cases where workspace_id=w and case_ref=first_ref;
  rev:=public.assess_report(w,a,first_ref,rev,'ambiguous','clarify','{"reply":"Which charge?"}');
  rev:=public.visitor_step(w,a,first_ref,'message',rev,'{"text":"Cancellation fee"}');
  perform public.assess_report(w,a,first_ref,rev,'cancellation','offer','{"reply":"Fee verified"}');
  select r.id into strict offer1 from public.resolutions r join public.support_cases c on c.id=r.case_id
    where c.workspace_id=w and c.case_ref=first_ref and r.amount_paise=5000;
  urgent:=public.report_issue(w,a,trip,gen_random_uuid(),'Unsafe driving','safety')->>'ref';
  begin
    perform public.visitor_step(w,a,first_ref,'confirm',0,jsonb_build_object('offer',offer1));
    raise exception 'safety override';
  exception when raise_exception then
    if sqlerrm<>'trip under safety review' then raise; end if;
  end;
  if (select count(*) from public.audit_logs where workspace_id=w and action='case_created')<>4
    then raise exception 'live count'; end if;
  perform set_config('request.jwt.claim.sub',w::text,true);
  perform set_config('role','authenticated',true);
  if not exists(select from public.support_cases where case_ref=first_ref and status='awaiting_confirmation')
    then raise exception 'missing rider case'; end if;
  perform set_config('role','service_role',true);
  perform public.open_visitor(w,'support_agent');
  begin
    perform public.report_issue(w,a,trip,gen_random_uuid(),complaint,'message');
    raise exception 'inactive rider';
  exception when no_data_found then null; end;
  perform set_config('request.jwt.claim.sub',w::text,true);
  perform set_config('role','authenticated',true);
  if not exists(select from public.support_cases where case_ref=urgent and category='safety')
    or exists(select from public.support_cases where case_ref=first_ref)
    then raise exception 'agent scope'; end if;
  perform set_config('request.jwt.claim.sub',gen_random_uuid()::text,true);
  if exists(select from public.support_cases) then raise exception 'workspace leak'; end if;
end $test$;
rollback;
