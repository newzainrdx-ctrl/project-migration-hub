# Roadmap

Migration of Novels Forever into this project (details: `.lovable/migrate-external-project/ledger.json`).

- [x] Move the app's pages, images and tests; build and 97 tests pass.
- [x] Create the data structure and the PDF, cover and announcement stores in this Lovable Cloud.
- [ ] Import existing records (waits on table exports from the old project).
- [ ] Import reader accounts and link them on first sign-in (waits on a users export).
- [ ] Owner signs up again in this new backend (the owner email gets the owner role automatically).
- [x] Sign-up: owner chose instant accounts, no email confirmation.
- [x] Safepay: save Live API/secret keys securely and select production.
- [x] Safepay alongside GetPay: cancelled by owner; remove Safepay instead without deleting existing records.
- [ ] GetPay: add keys and verify checkout, return and webhook (waits on keys).
- [ ] Re-upload PDFs, covers and the owner photo (waits on the files).
- [ ] Verify sign-up, sign-in, the owner area, payment notifications and the one-device limit in the running app.
- [x] Vercel: builds point at this project's backend.
- [ ] Vercel: owner adds https://novels-forever.vercel.app/** to the allowed return addresses so password-reset links work there.
- [ ] Vercel: connect this project's code to the Vercel site (owner does this via GitHub).
- [ ] Cutover: point GetPay webhooks at the live address.

## Current request
- [x] Remove Safepay from checkout and remove its application handlers; preserve database records.
- [x] Add an owner-only Backup section with the supported full Cloud export, storage/code/secrets checklist and safe transfer guidance.
- [x] Test GetPay-only checkout (mocked provider; no charge) and owner Backup with a temporary owner account on desktop/mobile; explain where data lives and separate-repository deployment.
