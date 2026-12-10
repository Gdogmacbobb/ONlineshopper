-- Applied after supabase/setup.sql on the dedicated project.
alter table public.shopper_listings add column owner_id uuid references auth.users(id) on delete cascade;
alter table public.shopper_listings add column provenance text not null default 'sample' check(provenance in ('sample','manual','authorized_feed'));
alter table public.shopper_listings add constraint shopper_listing_provenance_consistent check ((provenance='sample' and is_sample and owner_id is null) or (provenance='manual' and not is_sample and owner_id is not null) or (provenance='authorized_feed' and not is_sample and owner_id is null));
alter table public.shopper_listings add constraint shopper_manual_url_check check (provenance <> 'manual' or (source_url is not null and source_url ~* '^https://([a-z0-9-]+[.])*(therealreal[.]com|depop[.]com|vestiairecollective[.]com)/[^[:space:]]*$' and length(source_url)<=2048 and length(title)<=200 and decade in (1980,1990,2000,2010,2020) and designer in ('Chanel','Saint Laurent','Prada','Christian Louboutin','Dior','Gucci','Hermès') and category in ('Bag','Shoes','Belt','Shirt','Jacket','Dress')));
alter policy read_listings on public.shopper_listings using (owner_id is null or owner_id=(select auth.uid()));
grant insert,delete on public.shopper_listings to authenticated;
create policy own_manual_listing_insert on public.shopper_listings for insert to authenticated with check(owner_id=(select auth.uid()) and provenance='manual' and not is_sample);
create policy own_manual_listing_delete on public.shopper_listings for delete to authenticated using(owner_id=(select auth.uid()) and provenance='manual');
create index shopper_listings_owner_idx on public.shopper_listings(owner_id);
