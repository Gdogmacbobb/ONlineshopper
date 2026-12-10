create table public.shopper_alert_requests (
 user_id uuid primary key references auth.users(id) on delete cascade,
 phone_e164 text not null check (phone_e164 ~ '^[+][1-9][0-9]{7,14}$'),
 consent_version text not null check(consent_version='holiday-demo-v1'),
 requested_at timestamptz not null default now()
);
alter table public.shopper_alert_requests enable row level security;
revoke all on public.shopper_alert_requests from public,anon,authenticated;
grant select,insert,update,delete on public.shopper_alert_requests to authenticated;
grant select,delete on public.shopper_alert_requests to service_role;
create policy own_alert_requests on public.shopper_alert_requests for all to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create function public.shopper_request_alerts(p_phone text,p_rules jsonb,p_consent boolean) returns integer language plpgsql security invoker set search_path='' as $$
declare uid uuid:=auth.uid(); n integer;
begin
 if uid is null or p_consent is distinct from true then raise exception 'Explicit consent required'; end if;
 if p_phone is null or p_phone !~ '^[+][1-9][0-9]{7,14}$' then raise exception 'Enter a valid international phone number'; end if;
 n:=public.shopper_save_preferences(p_rules);
 if n=0 then raise exception 'Add a preference first'; end if;
 insert into public.shopper_alert_requests(user_id,phone_e164,consent_version,requested_at) values(uid,p_phone,'holiday-demo-v1',now()) on conflict(user_id) do update set phone_e164=excluded.phone_e164,consent_version=excluded.consent_version,requested_at=excluded.requested_at;
 return n;
end $$;
revoke execute on function public.shopper_request_alerts(text,jsonb,boolean) from public,anon;
grant execute on function public.shopper_request_alerts(text,jsonb,boolean) to authenticated;