-- Disposable local seeded database only. Every offer rolls back.
begin;
set local role service_role;
do $test$
declare
 w constant uuid := '12fff3f7-ce51-55c3-9a48-3dcf9ff20bc6';
 offer uuid;
 c record;
begin
 for c in select id,case_ref,category from public.support_cases where workspace_id=w
   and data_origin='demo' order by case_ref
 loop
   begin
     offer := public.issue_simulated_offer(w,c.id,
       case when c.category='cancellation' then 'DEMO-CANCEL-V1' else 'DEMO-DUP-V1' end,'deterministic');
     if c.case_ref not in ('UAR-84920','UAR-84921') or not exists (
        select from public.resolutions where id=offer and status='proposed'
          and amount_paise=case when c.case_ref='UAR-84920' then 34200 else 5000 end)
     then raise exception 'Unexpected offer for %',c.case_ref; end if;
   exception when raise_exception then
     if c.case_ref in ('UAR-84920','UAR-84921') or sqlerrm <>
       (case when c.case_ref='UAR-84922' then 'no refundable excess' else 'case not ready' end)
     then raise; end if;
   end;
 end loop;
 if (select count(*) from public.resolutions where workspace_id=w and status='proposed')<>2
   or (select count(*) from public.simulated_refunds where workspace_id=w)<>1
 then raise exception 'Offer or receipt count mismatch'; end if;
end $test$;
rollback;
