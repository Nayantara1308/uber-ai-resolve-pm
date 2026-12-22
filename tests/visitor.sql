-- Disposable local database with M3 seed only.
begin;
do $test$
declare
 w uuid:=gen_random_uuid(); a uuid; rev bigint; o uuid; b jsonb; ref text;
begin
 insert into auth.users(id) values(w);
 perform set_config('role','service_role',true);
 perform public.open_visitor(w,'rider');
 select id into strict a from public.profiles where workspace_id=w and is_current;
 foreach ref in array array['UAR-84920','UAR-84921','UAR-84922','UAR-84923','UAR-84924'] loop
 select revision into rev from public.support_cases where case_ref=ref and workspace_id=w;
 rev:=public.visitor_step(w,a,ref,'message',rev,'{"text":"Check this"}');
 if ref='UAR-84924' then continue; end if;
 rev:=public.visitor_step(w,a,ref,case when ref in ('UAR-84920','UAR-84921') then 'offer' else 'explain' end,rev,'{"reply":"Test"}');
 if ref in ('UAR-84920','UAR-84921') then
 select r.id into strict o from public.resolutions r join public.support_cases c on c.id=r.case_id where c.workspace_id=w and c.case_ref=ref;
 b:=jsonb_build_object('offer',o);
 rev:=public.visitor_step(w,a,ref,'confirm',rev,b);
 perform public.visitor_step(w,a,ref,'confirm',rev,b);
 end if;
 perform public.visitor_step(w,a,ref,'rate',rev,'{"rating":4}');
 end loop;
 perform public.open_visitor(w,'support_agent');
 select id into strict a from public.profiles where workspace_id=w and is_current;
 foreach ref in array array['UAR-84935','UAR-84927'] loop
 select revision into rev from public.support_cases where case_ref=ref and workspace_id=w;
 rev:=public.visitor_step(w,a,ref,'acknowledge',rev);
 rev:=public.visitor_step(w,a,ref,case when ref='UAR-84935' then 'disposition' else 'recommend' end,rev,'{"note":"Verified"}');
 end loop;
 if (select count(*) from public.simulated_refunds where workspace_id=w)<>3 then raise exception 'wrong receipt count'; end if;
 perform public.open_visitor(w,'rider',true);
 if exists(select from public.profiles where workspace_id=w and is_active) then raise exception 'reset';end if;
end $test$;
rollback;
