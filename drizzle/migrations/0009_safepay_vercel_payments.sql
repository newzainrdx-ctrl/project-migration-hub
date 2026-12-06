CREATE OR REPLACE FUNCTION public.start_safepay_payment(_plan_id uuid)
RETURNS TABLE(payment_id uuid, amount numeric, currency text, plan_name text)
LANGUAGE sql SECURITY DEFINER SET search_path = public AS $$
  SELECT * FROM public.start_getpay_payment(_plan_id);
$$;
REVOKE ALL ON FUNCTION public.start_safepay_payment(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.start_safepay_payment(uuid) TO authenticated, service_role;

CREATE OR REPLACE FUNCTION public.set_safepay_tracker(_payment_id uuid, _tracker text)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF auth.uid() IS NULL OR _tracker IS NULL OR _tracker !~ '^track_[A-Za-z0-9-]{8,80}$' THEN RETURN false; END IF;
  UPDATE public.payments SET tracker = _tracker
  WHERE id = _payment_id AND user_id = auth.uid() AND status = 'pending' AND tracker IS NULL;
  RETURN FOUND;
END $$;
REVOKE ALL ON FUNCTION public.set_safepay_tracker(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_safepay_tracker(uuid, text) TO authenticated, service_role;

CREATE OR REPLACE FUNCTION public.server_complete_safepay(_token text, _tracker text, _reference text, _amount numeric, _currency text)
RETURNS text LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE p public.payments;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.payment_server_keys WHERE token_hash = encode(extensions.digest(coalesce(_token,''), 'sha256'), 'hex')) THEN
    RAISE EXCEPTION 'Not allowed' USING ERRCODE = '42501';
  END IF;
  IF _tracker IS NULL OR _tracker !~ '^track_[A-Za-z0-9-]{8,80}$' THEN RETURN 'invalid_tracker'; END IF;
  SELECT * INTO p FROM public.payments WHERE tracker = _tracker FOR UPDATE;
  IF p.id IS NULL THEN RETURN 'not_found'; END IF;
  IF _amount IS NULL OR _amount::text IN ('NaN','Infinity','-Infinity') OR _amount <= 0 OR abs(_amount - p.amount) > 0.009 THEN RETURN 'amount_mismatch'; END IF;
  IF _currency IS NULL OR upper(_currency) <> upper(p.currency) THEN RETURN 'currency_mismatch'; END IF;
  IF _reference IS NULL OR _reference <> p.id::text THEN RETURN 'reference_mismatch'; END IF;
  IF p.status = 'paid' THEN RETURN 'already_paid'; END IF;
  PERFORM public.complete_payment(_tracker, _reference);
  RETURN 'paid';
END $$;
REVOKE ALL ON FUNCTION public.server_complete_safepay(text, text, text, numeric, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.server_complete_safepay(text, text, text, numeric, text) TO anon, authenticated, service_role;