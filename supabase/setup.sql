-- Setup for a dedicated Archive Shopper project.
-- Non-destructive: does not delete any existing data. Review before applying.
begin;

create table public.shopper_preferences (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 designer text not null check (designer in ('Chanel','Saint Laurent','Prada','Christian Louboutin','Dior','Gucci','Hermès')),
 decade smallint not null check (decade in (1980,1990,2000,2010,2020)),
 category text not null check (category in ('Bag','Shoes','Belt','Shirt','Jacket','Dress')),
 max_price numeric(12,2) check (max_price > 0),
 created_at timestamptz not null default now(),
 unique nulls not distinct(user_id, designer, decade, category, max_price)
);
create table public.shopper_listings (
 id uuid primary key default gen_random_uuid(),
 source text not null, external_id text not null, title text not null,
 designer text not null, decade smallint, category text not null,
 price_usd numeric(12,2) not null check(price_usd >= 0),
 source_url text, is_sample boolean not null default true,
 first_seen_at timestamptz not null default now(),
 unique(source, external_id)
);
create table public.shopper_alerts (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 listing_id uuid not null references public.shopper_listings(id) on delete cascade,
 channel text not null default 'whatsapp',
 status text not null default 'pending' check(status in ('pending','sent','failed')),
 created_at timestamptz not null default now(),
 unique(user_id, listing_id, channel)
);
create index on public.shopper_preferences(user_id);
create index on public.shopper_alerts(user_id);
create index on public.shopper_listings(designer,decade,category,price_usd);
alter table public.shopper_preferences enable row level security;
alter table public.shopper_listings enable row level security;
alter table public.shopper_alerts enable row level security;
revoke all on public.shopper_preferences, public.shopper_listings, public.shopper_alerts from anon, authenticated;

grant select,insert,update,delete on public.shopper_preferences to authenticated;
grant select on public.shopper_listings,public.shopper_alerts to authenticated;
grant select,insert,update,delete on public.shopper_preferences, public.shopper_listings, public.shopper_alerts to service_role;
create policy own_preferences on public.shopper_preferences for all to authenticated
 using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create policy read_listings on public.shopper_listings for select to authenticated using (true);
create policy own_alerts on public.shopper_alerts for select to authenticated using ((select auth.uid())=user_id);
create view public.shopper_matches with (security_invoker=true) as
select distinct p.user_id,l.id as listing_id
from public.shopper_preferences p join public.shopper_listings l
on p.designer=l.designer and p.decade=l.decade and p.category=l.category
and (p.max_price is null or l.price_usd<=p.max_price);
grant select on public.shopper_matches to authenticated,service_role;
commit;

create function public.shopper_save_preferences(p_rules jsonb) returns integer language plpgsql security invoker set search_path='' as $$ declare uid uuid := auth.uid(); n integer; begin if uid is null then raise exception 'Authentication required'; end if; if jsonb_typeof(p_rules) is distinct from 'array' or jsonb_array_length(p_rules)>50 then raise exception 'Maximum 50 preferences'; end if; delete from public.shopper_preferences where user_id=uid; insert into public.shopper_preferences(user_id,designer,decade,category,max_price) select distinct uid,x.designer,x.decade,x.category,x.max_price from jsonb_to_recordset(p_rules) as x(designer text, decade smallint, category text,max_price numeric); get diagnostics n=row_count; return n; end; $$; revoke execute on function public.shopper_save_preferences(jsonb) from public,anon; grant execute on function public.shopper_save_preferences(jsonb) to authenticated;

insert into public.shopper_listings(source,external_id,title,designer,decade,category,price_usd,is_sample) values ('The RealReal','demo1','Quilted flap bag','Chanel',1980,'Bag',1850,true),('Vestiaire Collective','demo2','Classic flap bag','Chanel',2010,'Bag',2600,true),('Depop','demo3','Nylon shoulder bag','Prada',1990,'Bag',440,true),('The RealReal','demo4','Patent pumps','Christian Louboutin',2010,'Shoes',290,true),('Vestiaire Collective','demo5','Leather waist belt','Saint Laurent',1980,'Belt',175,true),('Depop','demo6','Tailored jacket','Dior',2000,'Jacket',620,true),('The RealReal','demo7','Silk shirt','Gucci',1990,'Shirt',310,true),('Vestiaire Collective','demo8','Leather belt','Hermès',2000,'Belt',520,true) on conflict(source,external_id) do nothing;
