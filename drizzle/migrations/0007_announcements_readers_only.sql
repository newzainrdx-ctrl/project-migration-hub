drop policy if exists "Signed-in readers see announcements" on public.announcements;
create policy "Readers with a profile and the owner see announcements" on public.announcements
  for select to authenticated
  using (
    exists (select 1 from public.profiles p where p.user_id = (select auth.uid()))
    or (select public.has_role((select auth.uid()), 'admin'))
  );