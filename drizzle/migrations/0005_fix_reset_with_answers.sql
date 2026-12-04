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
  if o.failed_attempts + 1 >= 5 then
    update public.reader_onboarding set failed_attempts = 0, locked_until = now() + interval '1 hour' where user_id = uid;
  else
    update public.reader_onboarding set failed_attempts = o.failed_attempts + 1 where user_id = uid;
  end if;
  return 'wrong';
end $$;
revoke all on function public.reset_password_with_answers(text,text,text,text,text) from public;
grant execute on function public.reset_password_with_answers(text,text,text,text,text) to anon, authenticated;