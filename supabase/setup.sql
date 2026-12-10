-- Proposed setup for project anvpojpyaglsnemcqkis only.
-- Non-destructive: does not delete any existing data. Review before applying.
begin;
create schema if not exists archive_shopper;
create table archive_shopper.preferences (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 designer text not null check (designer in ('Chanel','Saint Laurent','Prada','Christian Louboutin','Dior','Gucci','Hermès')),
 decade smallint not null check (decade in (1980,1990,2000,2010,2020)),
 category text not null check (category in ('Bag','Shoes','Belt','Shirt','Jacket','Dress')),
 max_price numeric(12,2) check (max_price > 0),
 created_at timestamptz not null default now(),
 unique nulls not distinct(user_id, designer, decade, category, max_price)
);
create table archive_shopper.listings (
 id uuid primary key default gen_random_uuid(),
 source text not null, external_id text not null, title text not null,
 designer text not null, decade smallint, category text not null,
 price_usd numeric(12,2) not null check(price_usd >= 0),
 source_url text, is_sample boolean not null default true,
 first_seen_at timestamptz not null default now(),
 unique(source, external_id)
);
create table archive_shopper.alerts (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 listing_id uuid not null references archive_shopper.listings(id) on delete cascade,
 channel text not null default 'whatsapp',
 status text not null default 'pending' check(status in ('pending','sent','failed')),
 created_at timestamptz not null default now(),
 unique(user_id, listing_id, channel)
);
create index on archive_shopper.preferences(user_id);
create index on archive_shopper.alerts(user_id);
create index on archive_shopper.listings(designer,decade,category,price_usd);
alter table archive_shopper.preferences enable row level security;
alter table archive_shopper.listings enable row level security;
alter table archive_shopper.alerts enable row level security;
revoke all on schema archive_shopper from public, anon, authenticated;
grant usage on schema archive_shopper to authenticated, service_role;
grant select,insert,update,delete on archive_shopper.preferences to authenticated;
grant select on archive_shopper.listings,archive_shopper.alerts to authenticated;
grant select,insert,update,delete on all tables in schema archive_shopper to service_role;
create policy own_preferences on archive_shopper.preferences for all to authenticated
 using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create policy read_listings on archive_shopper.listings for select to authenticated using (true);
create policy own_alerts on archive_shopper.alerts for select to authenticated using ((select auth.uid())=user_id);
create view archive_shopper.matches with (security_invoker=true) as
select distinct p.user_id,l.id as listing_id
from archive_shopper.preferences p join archive_shopper.listings l
on p.designer=l.designer and p.decade=l.decade and p.category=l.category
and (p.max_price is null or l.price_usd<=p.max_price);
grant select on archive_shopper.matches to authenticated,service_role;
commit;
