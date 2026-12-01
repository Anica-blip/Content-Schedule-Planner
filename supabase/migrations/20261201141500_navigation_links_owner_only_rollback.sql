-- supabase/migrations/20261201141500_navigation_links_owner_only_rollback.sql
-- Project: Aurion 3C Mascot (cgxjqsbrditbteqhdyus)
-- Puts navigation_links back exactly as it was before 1 Dec 2026 (own-rows policies and the
-- original table grants). Only run this if the owner-only change has to be undone.

drop policy if exists "Owner can view links" on public.navigation_links;
drop policy if exists "Owner can insert links" on public.navigation_links;
drop policy if exists "Owner can update links" on public.navigation_links;
drop policy if exists "Owner can delete links" on public.navigation_links;

create policy "Users can view own links" on public.navigation_links
  for select to public using (auth.uid() = user_id);
create policy "Users can insert own links" on public.navigation_links
  for insert to public with check (auth.uid() = user_id);
create policy "Users can update own links" on public.navigation_links
  for update to public using (auth.uid() = user_id);
create policy "Users can delete own links" on public.navigation_links
  for delete to public using (auth.uid() = user_id);

grant insert, select, update, delete, truncate, references, trigger
  on public.navigation_links to anon, authenticated;
