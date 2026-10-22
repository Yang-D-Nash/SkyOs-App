# Optional Android contact draft — 2026-10-22

Contact/address persistence is explicit rather than automatic: save, replace form
and delete local copy each require confirmation. Data is bound to the current
Firebase account and uses the existing AES-GCM/Keystore atomic no-backup adapter,
with a separate authenticated `contact-v1/<uid>` scope. Guest forms are not saved.
Fields: name/email/WhatsApp/street/extra/postal code/city/country, bounded to 500
characters each. No payment method, authorization, consent, order or price data.

The collapsed card does not silently fill forms after restart. Saved data can be
explicitly applied; current form replacement is confirmed. Switching accounts
clears address/contact edits, message and payment choice. Same-account profile
updates no longer overwrite the in-progress contact fields. Removing the saved
copy does not erase visible input, cart, pending checkout or order.

Release Kotlin compilation and aggregate static checks passed. No data saved in
a running app, no installation or functional acceptance. Privacy/key-failure/
restart/account-switch acceptance still required. Text localization and matching
iOS affordance remain outstanding; this optional convenience UI is **not** claimed
as iOS UI parity. The full iOS/Android form-state contract must be reconciled before
whole-app parity. CartViewModel legacy responsibilities still need decomposition.
