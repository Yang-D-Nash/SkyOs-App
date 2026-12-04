# Skydown Privacy

Status: operator baseline updated 19 July 2026 for product and implementation alignment.

## 1. Controller / Operator

The repository currently identifies the operator contact for Skydown as:

- `Nguyen Phuong Ngoc Anh (Yang D. Nash - Skydown)`
- `Erich-Plate-Weg 44, 22419 Hamburg, Germany`
- `skydownent@gmail.com`
- `+49 173 1545312`

This document describes the current data-handling baseline reflected in the repository and related
compliance notes for the current Skydown launch package.

## 2. Data We Process

Depending on the active features and the user's actions, Skydown can process:

- account and authentication data
- profile data
- uploaded media metadata
- AI prompts, optional file attachments, recent conversation context, outputs, account identifier, and related usage metadata
- membership and entitlement data
- order, payment, shipping, and support-related data
- legal-consent and support-routing data
- technical logs, runtime status, and abuse-prevention signals

## 3. Why We Process Data

Typical purposes include:

- providing login and account access
- showing and maintaining user profile data
- enabling AI and agent features after the user has opted in to AI data sharing
- delivering membership and restore behavior
- operating merch orders and payment confirmation
- securing the service and limiting abuse
- responding to support, legal, and account requests
- maintaining product reliability and release quality

Where required by applicable law, additional consent or disclosure may be needed for specific features.

## 4. Services and Processors Used In The Repo

Depending on what is enabled, the repo currently integrates with or prepares for:

- Firebase / Google Cloud for Auth, Firestore, Storage, Cloud Functions, and App Check
- Apple App Store for subscription and distribution flows
- Shopify for catalog and commerce operations
- Stripe and Klarna for hosted payment flows where active
- an owner-operated AI gateway (FreeLLMAPI) for AI chat and visuals after AI consent, which forwards requests to changing AI providers (including Google Gemini/Google AI Studio, NVIDIA, Mistral, Groq, Cloudflare Workers AI, OpenRouter, Zhipu); Google Gemini through Vertex AI / Genkit as fallback and for agent execution
- optional xAI/Grok, Manus BYOS, owner-managed Activepieces, or user-owned Activepieces/n8n workflow routes where explicitly configured for Agent/automation
- owner-managed Activepieces workflow gateway, optional user-owned Activepieces/n8n workflows, and optional Manus BYOS

Some of these providers may act as processors, and some may have their own independent platform role.
See the compliance register in `docs/compliance/` for the current internal view.

## 5. AI and Automation Requests

AI, automation, or BYOS features remain off for the account until the user enables AI data sharing or configures the relevant external route. If these features are used:

- AI prompts, optional file attachments, recent conversation context, account identifier, usage metadata, and AI outputs may be sent to changing AI providers through the Skydown AI gateway (including Google Gemini, NVIDIA, Mistral, Groq, Cloudflare, OpenRouter, Zhipu)
- Agent or automation requests may also be sent to xAI/Grok, Manus BYOS, Activepieces, or n8n only when that route is configured and selected
- usage may be logged for quotas, supportability, and abuse prevention
- AI projects and custom assistants (name, icon, instructions, starter questions) are stored server-side for the account; their instructions are added to the user's own AI requests in that project or with that assistant. Deleting a project or assistant removes it and its instructions; the chats themselves stay until deleted
- the Co-Writer stores a text-only style profile and a personal library ("Dein Gedächtnis": own lyrics, ideas, notes, scene descriptions the user chose to save) server-side for the account, readable only by the server. Up to six matching library entries are added to a Co-Writer request when the user keeps "use my library" on. Photos, videos and voice memos are never stored. Users can view, edit, and delete the profile, single entries, or the whole library in the app at any time
- prompts should not contain unnecessary secrets or high-sensitivity data
- account-scoped external automation settings should remain isolated per user
- third-party providers used for AI or automation must provide appropriate contractual, technical, and organizational protection for the shared data

## 6. Legal Bases and Regional Notes

Where GDPR or similar frameworks apply, processing can rely on one or more of:

- contract performance
- consent where separately requested
- legitimate interests such as platform security, supportability, and abuse prevention
- legal obligations related to accounting, tax, or regulatory duties

Final release disclosures should map legal bases precisely for the active markets and features.

## 7. Retention

Retention in Skydown is purpose-based and feature-dependent. Examples visible in the repo include:

- account-related data retained while the account is active, plus any required legal or technical period
- AI history retention controlled by plan-aware settings where implemented
- order and payment-related data retained as required for fulfillment and legal obligations
- technical logs retained only as long as reasonably needed for security and operations

## 8. Sharing and Transfers

Data is shared only to the extent required to provide the enabled service, process payments,
fulfill orders, secure the platform, or satisfy legal obligations. International transfers may
occur depending on the providers in use. Final release disclosures should document the active
transfer basis for each enabled provider.

## 9. Security

The repo includes several concrete safeguards:

- role-aware access control
- Firestore and Storage rules
- upload slot validation
- App Check
- runtime lockdown and write-disable controls
- server-side authority for privileged mutations
- secret management outside the repo for sensitive credentials

No security measure is absolute, but Skydown is designed to avoid treating UI hiding as real security.

## 10. User Rights

Depending on applicable law, users may have rights such as access, correction, deletion, objection,
restriction, portability, and complaint rights. Operational handling notes for these requests live in
the compliance materials under `docs/compliance/`.

## 11. Contact and Deletion Requests

For the current repository baseline, privacy and deletion requests should be routed to:

- `skydownent@gmail.com`
- `+49 173 1545312`

Production support and legal routing use the operator contact above.
