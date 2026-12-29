-- Durcissement Supabase Brigi+ Scan
-- Ne pas exposer la fonction de création de profil via l’API REST.
revoke execute on function public.handle_new_user() from public;

-- Éviter de réévaluer auth.uid() pour chaque ligne RLS.
drop policy if exists "profile owner read" on public.profiles;
drop policy if exists "profile owner write" on public.profiles;
create policy "profile owner read" on public.profiles for select
  using (id = (select auth.uid()) or (select public.is_teacher()));
create policy "profile owner write" on public.profiles for all
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

drop policy if exists "flight owner or teacher read" on public.flights;
drop policy if exists "flight owner insert" on public.flights;
drop policy if exists "flight owner delete" on public.flights;
create policy "flight owner or teacher read" on public.flights for select
  using (user_id = (select auth.uid()) or (select public.is_teacher()));
create policy "flight owner insert" on public.flights for insert
  with check (user_id = (select auth.uid()));
create policy "flight owner delete" on public.flights for delete
  using (user_id = (select auth.uid()));

drop policy if exists "detection owner or teacher read" on public.detections;
drop policy if exists "detection owner insert" on public.detections;
create policy "detection owner or teacher read" on public.detections for select
  using (exists (select 1 from public.flights f where f.id = flight_id and (f.user_id = (select auth.uid()) or (select public.is_teacher()))));
create policy "detection owner insert" on public.detections for insert
  with check (exists (select 1 from public.flights f where f.id = flight_id and f.user_id = (select auth.uid())));
