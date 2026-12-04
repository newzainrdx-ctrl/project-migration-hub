create table public.reader_onboarding (
  user_id uuid primary key,
  q1 text, q2 text, q3 text,
  a1_hash text, a2_hash text, a3_hash text,
  channels_joined_at timestamptz,
  failed_attempts int not null default 0,
  locked_until timestamptz,
  updated_at timestamptz not null default now()
);
grant select on public.reader_onboarding to authenticated;
grant all on public.reader_onboarding to service_role;
alter table public.reader_onboarding enable row level security;
create policy "Readers see own onboarding" on public.reader_onboarding for select to authenticated using ((select auth.uid()) = user_id);
revoke select on public.reader_onboarding from authenticated;
grant select (user_id, q1, q2, q3, channels_joined_at) on public.reader_onboarding to authenticated;

create or replace function public.normalize_answer(_a text) returns text language sql immutable set search_path = public as $$
  select regexp_replace(lower(btrim(coalesce(_a, ''))), '\s+', ' ', 'g')
$$;

create or replace function public.set_security_answers(_q1 text, _a1 text, _q2 text, _a2 text, _q3 text, _a3 text)
returns void language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'Sign in first'; end if;
  if char_length(btrim(coalesce(_q1,''))) < 3 or char_length(btrim(coalesce(_q2,''))) < 3 or char_length(btrim(coalesce(_q3,''))) < 3
     or char_length(_q1) > 200 or char_length(_q2) > 200 or char_length(_q3) > 200 then
    raise exception 'Choose three questions';
  end if;
  if lower(btrim(_q1)) in (lower(btrim(_q2)), lower(btrim(_q3))) or lower(btrim(_q2)) = lower(btrim(_q3)) then
    raise exception 'Choose three different questions';
  end if;
  if char_length(public.normalize_answer(_a1)) < 2 or char_length(public.normalize_answer(_a2)) < 2 or char_length(public.normalize_answer(_a3)) < 2
     or char_length(_a1) > 100 or char_length(_a2) > 100 or char_length(_a3) > 100 then
    raise exception 'Each answer must be 2 to 100 characters';
  end if;
  insert into public.reader_onboarding (user_id, q1, q2, q3, a1_hash, a2_hash, a3_hash, updated_at)
  values (uid, btrim(_q1), btrim(_q2), btrim(_q3),
    extensions.crypt(public.normalize_answer(_a1), extensions.gen_salt('bf')),
    extensions.crypt(public.normalize_answer(_a2), extensions.gen_salt('bf')),
    extensions.crypt(public.normalize_answer(_a3), extensions.gen_salt('bf')), now())
  on conflict (user_id) do update set q1 = excluded.q1, q2 = excluded.q2, q3 = excluded.q3,
    a1_hash = excluded.a1_hash, a2_hash = excluded.a2_hash, a3_hash = excluded.a3_hash,
    failed_attempts = 0, locked_until = null, updated_at = now();
end $$;

create or replace function public.mark_channels_joined() returns void language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'Sign in first'; end if;
  insert into public.reader_onboarding (user_id, channels_joined_at) values (auth.uid(), now())
  on conflict (user_id) do update set channels_joined_at = coalesce(reader_onboarding.channels_joined_at, now());
end $$;

create or replace function public.get_security_questions(_email text)
returns table(q1 text, q2 text, q3 text) language plpgsql security definer set search_path = public, auth as $$
begin
  perform pg_sleep(0.3);
  return query select o.q1, o.q2, o.q3 from public.reader_onboarding o join auth.users u on u.id = o.user_id
    where lower(u.email) = lower(btrim(coalesce(_email,''))) and o.a1_hash is not null
      and not exists (select 1 from public.user_roles r where r.user_id = u.id and r.role in ('admin','helper'));
end $$;

create or replace function public.reset_password_with_answers(_email text, _a1 text, _a2 text, _a3 text, _new_password text)
returns text language plpgsql security definer set search_path = public, auth, extensions as $$
declare o public.reader_onboarding; uid uuid;
begin
  perform pg_sleep(0.4);
  if char_length(coalesce(_new_password,'')) < 6 or char_length(_new_password) > 72 then
    raise exception 'Password must be 6 to 72 characters';
  end if;
  select u.id into uid from auth.users u where lower(u.email) = lower(btrim(coalesce(_email,'')));
  if uid is null or exists (select 1 from public.user_roles r where r.user_id = uid and r.role in ('admin','helper')) then
    return 'wrong';
  end if;
  select * into o from public.reader_onboarding where user_id = uid for update;
  if o.user_id is null or o.a1_hash is null then return 'wrong'; end if;
  if o.locked_until is not null and o.locked_until > now() then return 'locked'; end if;
  if extensions.crypt(public.normalize_answer(_a1), o.a1_hash) = o.a1_hash
     and extensions.crypt(public.normalize_answer(_a2), o.a2_hash) = o.a2_hash
     and extensions.crypt(public.normalize_answer(_a3), o.a3_hash) = o.a3_hash then
    update auth.users set encrypted_password = extensions.crypt(_new_password, extensions.gen_salt('bf')), updated_at = now() where id = uid;
    update public.reader_onboarding set failed_attempts = 0, locked_until = null where user_id = uid;
    return 'ok';
  end if;
  update public.reader_onboarding set failed_attempts = failed_attempts + 1,
    locked_until = case when failed_attempts + 1 >= 5 then now() + interval '1 hour' else null end,
    failed_attempts = case when failed_attempts + 1 >= 5 then 0 else failed_attempts + 1 end
    where user_id = uid;
  return 'wrong';
end $$;

revoke all on function public.set_security_answers(text,text,text,text,text,text) from public, anon;
grant execute on function public.set_security_answers(text,text,text,text,text,text) to authenticated;
revoke all on function public.mark_channels_joined() from public, anon;
grant execute on function public.mark_channels_joined() to authenticated;
revoke all on function public.get_security_questions(text) from public;
grant execute on function public.get_security_questions(text) to anon, authenticated;
revoke all on function public.reset_password_with_answers(text,text,text,text,text) from public;
grant execute on function public.reset_password_with_answers(text,text,text,text,text) to anon, authenticated;