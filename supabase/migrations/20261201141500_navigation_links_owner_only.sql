-- supabase/migrations/20261201141500_navigation_links_owner_only.sql
-- Project: Aurion 3C Mascot (cgxjqsbrditbteqhdyus)
-- Applied 1 Dec 2026 as migration "navigation_links_owner_only" (Champ, at Chef's request).
-- Rollback: 20261201141500_navigation_links_owner_only_rollback.sql
--
-- navigation_links: owner-only (Cooking Lab Standard B3, B4).
-- Replaces the four "own rows" policies (any signed-in account could manage its own rows)
-- with owner-only policies that use public.is_owner().

drop policy if exists "Users can view own links" on public.navigation_links;
drop policy if exists "Users can insert own links" on public.navigation_links;
drop policy if exists "Users can update own links" on public.navigation_links;
drop policy if exists "Users can delete own links" on public.navigation_links;

alter table public.navigation_links enable row level security;

create policy "Owner can view links" on public.navigation_links
  for select to authenticated using (public.is_owner());
create policy "Owner can insert links" on public.navigation_links
  for insert to authenticated with check (public.is_owner() and auth.uid() = user_id);
create policy "Owner can update links" on public.navigation_links
  for update to authenticated
  using (public.is_owner() and auth.uid() = user_id)
  with check (public.is_owner() and auth.uid() = user_id);
create policy "Owner can delete links" on public.navigation_links
  for delete to authenticated using (public.is_owner() and auth.uid() = user_id);

-- Visitors get no access at all; signed-in accounts lose the table-level extras.
revoke all on public.navigation_links from anon;
revoke truncate, references, trigger on public.navigation_links from authenticated;
