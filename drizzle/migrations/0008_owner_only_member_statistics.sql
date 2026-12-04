CREATE OR REPLACE FUNCTION public.get_member_counts()
RETURNS TABLE(total_members bigint, signed_in_members bigint)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path TO 'public'
AS $function$
BEGIN
  IF NOT coalesce(public.has_role(auth.uid(), 'admin'), false) THEN
    RAISE EXCEPTION 'Only the owner can view member statistics' USING ERRCODE = '42501';
  END IF;
  RETURN QUERY
  SELECT count(*), count(*) FILTER (WHERE u.last_sign_in_at IS NOT NULL)
  FROM auth.users u
  WHERE lower(coalesce(u.email, '')) !~ '^agent-test\+[a-z0-9]+@example\.com$';
END;
$function$;
REVOKE EXECUTE ON FUNCTION public.get_member_counts() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_member_counts() TO authenticated, service_role;

CREATE OR REPLACE FUNCTION public.get_reader_countries()
RETURNS TABLE(country_code text, readers bigint)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path TO 'public'
AS $function$
BEGIN
  IF NOT coalesce(public.has_role(auth.uid(), 'admin'), false) THEN
    RAISE EXCEPTION 'Only the owner can view reader countries' USING ERRCODE = '42501';
  END IF;
  RETURN QUERY
  SELECT p.country_code, count(*) FROM public.profiles p
  WHERE p.country_code IS NOT NULL
  GROUP BY p.country_code ORDER BY count(*) DESC, p.country_code;
END;
$function$;
REVOKE EXECUTE ON FUNCTION public.get_reader_countries() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_reader_countries() TO authenticated, service_role;