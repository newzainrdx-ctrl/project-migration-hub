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
  IF coalesce(_reference,'') <> '' AND _reference <> p.id::text THEN RETURN 'reference_mismatch'; END IF;
  IF p.status = 'paid' THEN RETURN 'already_paid'; END IF;
  PERFORM public.complete_payment(_tracker, p.id::text);
  RETURN 'paid';
END $$;
REVOKE ALL ON FUNCTION public.server_complete_safepay(text, text, text, numeric, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.server_complete_safepay(text, text, text, numeric, text) TO anon, authenticated, service_role;