# SkyOS User Guide

Documented local source: **1 November 2026**. This guide describes the current native iOS/Android implementation, not a claim that every feature is enabled in the public store build. An earlier `1.0.7 (10059)` was installed on the owner's iPhone; later interaction and hygiene changes were not installed by those passes. Installation, server rollout and store release are separate decisions. See the [current UX checkpoint](design/CONSUMER_SPATIAL_UX_2026-11-01.md) and [verification record](preupdate-hygiene-2026-11-01.md).

SkyOS is designed to feel like a calm operating surface for creator work. Most users should be able to move through Home, AI, Music, Profile, Membership, Settings, Shop, Orders, and Support without needing internal product knowledge.

## First Start

1. Open the app. Public areas can be browsed as a guest where available; sign in for personal chat, AI/account work and purchases when required.
2. Let the session restore before starting a purchase, AI request, or profile change.
3. Use Home as the first orientation point.
4. Open Settings when you need account, membership, legal, or support actions.
5. The optional Tour/Guide can explain the app and its AI/Agent/workflow inputs. It is help, not a requirement to use the app; opening it does not run a model, place an order or execute a workflow.

If the app shows an offline, loading, or retry state, wait for the action to finish before repeating the same request. SkyOS is built to avoid duplicate work, but repeated taps during a network change can still create confusing expectations.

## Home

Home is the daily entry point, not a complete list of every tool.

Use it to:

- open music from the photographic entry and use the direct Film, Pieces and Studio destinations
- choose the Music or Video lane in the shared discovery area instead of reading two long media sections
- open Chats when that feature is available
- expand **Dein Bereich / Your space** for reminders, tasks, notes and, for the owner, briefing controls
- expand **Welt & Projekte / World & projects** for services, project preparation, brand context and artist/social links

The personal area keeps the existing creation forms and managers. Loading/recovery errors and running briefing work must not be mistaken for empty content. The compact counters describe available app data, not a guarantee that every cloud record has been loaded.

Healthy Home behavior:

- cards and signals load without blocking the whole screen
- empty states explain what appears there later
- errors offer a retry or a clear next step
- stale content refreshes after returning to foreground or pulling to refresh where supported

## AI

The AI area provides bot-style support for fast prompts and visual/text assistance. AI is membership-aware, usage-aware, and designed to explain limits calmly.

The conversation is the main surface:

1. Use the message field to continue the current conversation.
2. During a response, the send position becomes **Stop**. Stopping is different from deleting the conversation. A next draft can remain editable while a response is running.
3. Open the expanded request editor for supported text/visual options and starters. That editor explicitly starts a **new chat**; it is not the same action as sending a follow-up in the current thread.
4. Use the session selector for saved conversations and the small options action for management. Deletion requires confirmation; check the selected conversation before confirming.
5. Open **Tarif & Nutzung / Plan & usage** for available quota details and membership access. Ordinary details are optional; exceptional warnings, access reasons and retry/reset guidance stay near the composer. Missing usage data is not a zero-cost or unlimited-use statement.

Options that would change an in-flight request are disabled while it runs. A quota notice is a server-supplied usage snapshot, not a live Firebase invoice or a promise that the whole app has a hard euro cap. Provider errors, unavailable features and actual entitlement checks still apply.

Use AI for:

- drafts, hooks, ideas, captions, and concept work
- lightweight creative exploration
- visual prompt support where available
- membership-aware suggestions and upgrade context

Good practice:

- do not paste sensitive financial, legal, medical, or private third-party data unless the product explicitly supports that workflow
- review AI output before publishing or sending it
- use retry only after a visible error or timeout
- check Membership or Settings if usage limits appear unexpectedly

## Agent

Agent is for more structured work than the normal AI chat. It is better suited to planning, step-by-step output, workflow thinking, and guided creative production.

Choose AI, Agent or the labelled workflow action from the tools area. Preparing a suggestion, confirming it and actually executing an external workflow are different steps. External execution depends on the configured account, available capabilities and server authorization; a visible plan is not proof that an action was executed. Review the target and any confirmation before allowing an action that changes data or contacts another service.

Expected states:

- progress states should explain that work is ongoing
- limit states should include a human-readable reason
- retry should be available after recoverable errors
- membership hints should not block normal reading of existing output

## Music

Music contains creator media surfaces such as tracks, artist pages, beat hub, and related content.

Use Music to:

- browse available tracks and media
- open creator pages
- preview or launch supported embedded players
- return to Home or Profile after listening

Studio is a separate entry before the artist/media catalog, not another artist filter. The Studio view introduces the work, keeps real contact links available and lets you expand service descriptions. Recording is presented separately from Nicma's mixing/mastering offering. Opening a contact link or preparing a local project draft does not automatically make a booking or send a message.

If a player fails to open, check network state first. Some embedded providers also depend on the external service being available.

## Video

Video surfaces support approved video content and external provider previews where configured.

Expected behavior:

- public videos are readable without owner controls
- owner/admin editing controls should not appear to normal users
- unsupported provider data should fail safely instead of exposing broken players

## Shop And Cart

Shop is used for browsing products and opening product details. Cart stores selected items and starts checkout when checkout is enabled for the current user and runtime state.

Before checkout:

- verify item, size, color, quantity, and price
- review shipping/contact fields
- use the visible checkout or submit action once
- wait for the confirmation or error state before retrying

If checkout is unavailable, SkyOS should explain the state instead of silently failing.

### Inspecting a piece

Choose the offered colour and size before adding a piece. The image gallery uses the available images for the selected variant; a missing matching image is not permission to assume another colour is identical.

Open the product image for full-screen inspection. Pinch or use the zoom controls to enlarge it from **1× to 4×**, move around the enlarged image and reset to the fitted view. The percentage shown is the image magnification, not a loading percentage. Previous/next image and close controls stay outside the transformed image. Image/viewport changes reset zoom; at original size, horizontal swiping belongs to the gallery.

These are supplied product photographs, not a freely rotatable 3D model. Zoom cannot reveal an unphotographed reverse side, recover missing image detail or guarantee fit/material quality. The spatial light and shadow around a piece do not modify its product colours. Model photographs can appear in the same gallery when the owner adds them.

### Checkout and payment

A visible catalog and an open shop are different states. The owner can keep the shop closed while products remain available to browse. Only offered, valid selections can be purchased when the runtime and account allow checkout.

The app opens the configured payment flow; available payment methods depend on that flow and the customer's eligibility. Returning from checkout, closing a browser or seeing an order entry is **not** proof of payment. The server confirms payment separately. Do not create a second purchase merely because the return is delayed; use the displayed pending/recovery/support path.

For the documented manual-POD model, the owner orders production after confirmed payment. The current product detail states delivery of up to six weeks from confirmed payment and that shipping costs are shown before purchase; always review the actual terms shown for your order.

## Orders

Orders show order status for the signed-in user. Normal users can read their own orders. Owner users can manage orders globally.

Users can expect:

- pending or confirmed order records according to the server state, with refresh/recovery when needed
- payment, shipping, fulfillment, and total details where available
- clear empty states when no orders exist
- support guidance when order data cannot load

Payment and fulfillment are separate. Owner fulfillment updates can show preparation, production arranged, shipment and completion, with a tracking number/link when provided. A tracking entry is a manual order update, not an automatic carrier-delivery guarantee. Technical payment references are available under Details rather than taking over the overview. Internal supplier references and production costs are not customer order information.

Payment confirmation is server-owned. Neither the customer nor a generic owner UI toggle should turn an unverified payment into a paid order. Refunds/cancellations are not handled by deleting the order.

## Chats and Notifications

Where enabled, Chats opens the existing person-to-person conversation list. Use the visible sending, loading, retry and connection states; a loaded conversation does not itself prove delivery or that the other person is online. Group chats are **not enabled by the current UX work** and require a separate feature release.

Chat/order notifications depend on permissions, preferences, server delivery configuration and the device. Open the app and check the actual conversation or order when a notification is missing. Order payment, preparation and shipment messages must follow confirmed order events, not a local button press. Notification delivery and email/invoice availability are not guaranteed by the presence of their UI controls.

## Profile

Profile is the user identity and dashboard surface.

Use it to:

- review visible identity information
- manage profile presentation where enabled
- check activity and account context
- access creator-relevant media or quick actions

Treat profile changes as saved only after the UI confirms the operation. If a save fails, keep the draft and use the displayed retry/recovery path after checking connectivity.

## Membership

Membership controls plan visibility, upgrades, restore, and entitlement refresh. Store billing is handled through native platform paths.

Use Membership to:

- view the current plan
- upgrade where available
- restore purchases after reinstall, device change, or account mismatch
- refresh status after a store action

Important:

- purchase confirmation can take time to sync
- restore depends on the Apple or Google account used for the purchase
- plan labels should match the current entitlement state, not only local UI memory

## Settings

Settings is the trust and control center.

In **Mein Konto / My account**, choose a short icon-labelled destination:

- **Profil / Profile:** identity and profile editing; expand **Konto verwalten / Manage account** for session/account actions. Account deletion remains explicitly confirmed.
- **Abo / Plan:** available membership, usage and purchase/restore information.
- **Mitteilungen / Notifications:** notification permission/settings and device-language context.
- **Darstellung / Appearance:** light, dark or automatic appearance.
- **Hilfe / Help:** guidance, support, privacy and legal information.

The app-bar area chooser remains reachable when reading a long section. Selecting or reselecting a destination brings its heading and short explanation into view. Returning from a child view keeps the chosen area; an account/role change may reset or restrict it. Owner/administration controls stay separate from ordinary personal settings. The icon is not the only cue: the section name and explanation remain available.

Use it for:

- account and session actions
- membership and billing restore
- AI/account controls
- support
- legal documents
- admin/owner areas when your role allows it

High-trust actions such as logout, account deletion, support or billing restore should be explicit. Do not assume deletion or another destructive action can be undone. A successful build or this guide is not a guarantee of end-to-end billing, delivery or data-recovery behavior.

## Support

Use Support from Settings for account, billing, order, membership, and product questions.

When contacting support, include:

- account email
- platform and app version if visible
- affected area
- time of the issue
- screenshots when safe and useful
- order or purchase reference if relevant

Do not include passwords, private keys, full payment card numbers, or unnecessary third-party personal data.

## Verification and Current Limits

The local hygiene record documents successful client compilation, Android static analysis and source/resource checks. These checks do not replace native accessibility, keyboard, zoom/paging, account-switch, realtime chat, actual payment or notification acceptance. No new functional tests, real purchases, messages or model calls were run by the hygiene pass. Use the current in-app state and support path when the installed version differs from this source guide.
