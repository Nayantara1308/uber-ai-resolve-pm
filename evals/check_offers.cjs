// Disposable PostgreSQL. No network or Supabase credentials. Never invokes confirmation.
const fs=require("node:fs");
const {PGlite}=require(process.env.UAR_TEMP+"/node_modules/@electric-sql/pglite");
const migration=fs.readFileSync("supabase/migrations/20261222104600_initial_schema.sql","utf8");
async function verify(pg,item) {
 const f=item.facts;
 const fee=f.type==="fee";
 const type=fee?"cancellation":"duplicate";
 const q=async(sql,params=[])=>(await pg.query(sql,params)).rows[0];
 await pg.exec("begin");
 try {
  const {w}=await q("insert into auth.users values(gen_random_uuid()) returning id w");
  const {actor}=await q("insert into profiles(workspace_id,display_name,city,role,selectable,is_current) values($1,'Synthetic','Pune','rider',true,true) returning id actor",[w]);
  const {trip}=await q(`insert into trips(workspace_id,trip_ref,rider_id,city,pickup,destination,service_type,
    status,trip_at,matched_at,cancelled_at,cancelled_by,platform_fault_verified,fare_paise)
    values($1,'test',$2,'Pune','A','B','demo',$3,now()-interval '1 hour',now()-interval '30 minutes',
    now()-interval '30 minutes'+$4::int*interval '1 second',$5,$6,$7) returning id trip`,
    [w,actor,fee?"cancelled":"completed",fee?f.seconds:null,f.actor||null,!!f.fault,f.fare_paise||0]);
  for(const [i,p] of f.payments.entries()){
   if(f.missing_capture)return null;
   await q(`insert into payments(workspace_id,trip_id,charge_type,capture_id,amount_paise,status,initiated_at,settled_at)
     values($1,$2,$3,$4,$5,$6,now()-interval '2 minutes',now()-$7::int*interval '1 second')`,
     [w,trip,fee?"cancellation":"fare","capture"+i,p.amount_paise,p.status,f.tie?0:i]);
  }
  const {k}=await q(`insert into support_cases(workspace_id,case_ref,rider_id,trip_id,issue_key,category,status,safety_status)
    values($1,'case',$2,$3,'test',$4,'investigating','clear') returning id k`,[w,actor,trip,type]);
  await pg.exec("set local role service_role");
  const {offer}=await q("select issue_simulated_offer($1,$2,$3,'ai_assisted') offer",[w,k,fee?"DEMO-CANCEL-V1":"DEMO-DUP-V1"]);
  return Number((await q("select amount_paise from resolutions where id=$1",[offer])).amount_paise);
 }catch(e){
  if(e.code==="P0001" && ["duplicate evidence not conclusive","no refundable excess","incomplete cancellation evidence","unsettled or already corrected"].includes(e.message))return null;
  throw e;
 }finally{await pg.exec("rollback")}
}
(async()=>{
 const input=JSON.parse(fs.readFileSync(0,"utf8"));
 const pg=new PGlite();
 try{
 
 await pg.exec(`create role anon nologin; create role authenticated nologin; create role service_role nologin bypassrls;
 create schema auth;
 create table auth.users(id uuid primary key,email text,phone text,encrypted_password text,is_anonymous boolean,banned_until timestamptz,created_at timestamptz,updated_at timestamptz);
 create function auth.uid() returns uuid language sql stable as $$ select coalesce(nullif(current_setting('request.jwt.claim.sub',true),''),nullif(current_setting('request.jwt.claims',true),'')::jsonb->>'sub')::uuid $$;
 grant usage on schema auth,public to authenticated,anon,service_role;
 grant execute on function auth.uid() to authenticated,anon,service_role;
 alter default privileges in schema public grant all on tables to authenticated,anon,service_role;
 alter default privileges in schema public grant execute on functions to authenticated,anon,service_role;`);
 
 await pg.exec(migration);
 const results={};
 for(const x of input)results[x.id]=await verify(pg,x);
 console.log(JSON.stringify(results));
 }finally{await pg.close()}
})().catch(e=>{console.error(e.code,e.message);process.exitCode=1})
