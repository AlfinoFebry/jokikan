# Jokikan — MVP Feature List

**Version:** 1.0  
**Date:** 2026-04-15  
**Status:** Draft  

---

## Overview

This document defines the Minimum Viable Product (MVP) feature set for Jokikan. Each feature is specified with delivery-ready detail including user stories, acceptance criteria, priority, dependencies, risks, and expected impact. Features are ordered by priority and critical-path dependency.

### Priority Definitions

| Priority | Meaning |
|----------|---------|
| **P0 — Must Have** | Launch blocker. The MVP cannot ship without this feature. |
| **P1 — Should Have** | High value and expected at launch, but the app is technically functional without it. |
| **P2 — Nice to Have** | Enhances experience but can be deferred to a fast-follow release if timeline is tight. |

---

## Feature 1: User Registration & Profile Management

**Priority:** P0 — Must Have

### Feature Description

Users register using their Indonesian phone number with OTP verification. Upon successful verification, they complete a minimal profile (display name, optional photo and bio). A single account supports both Requester and Provider roles without mode switching. The profile displays aggregate stats (rating, completed tasks) that build over time.

### User Story

> *As a new user, I want to register with my phone number and create a profile so that I can start using the marketplace as either a Requester or a Provider.*

### Acceptance Criteria

- [ ] User can enter a valid Indonesian phone number (+62 format) on the registration screen.
- [ ] System sends a 6-digit OTP to the provided phone number. OTP expires after 5 minutes.
- [ ] User can input the OTP to verify their number. Maximum 3 OTP attempts before cooldown (60 seconds).
- [ ] After OTP verification, user is prompted to enter: display name (required, 2–50 chars), profile photo (optional), and bio (optional, max 200 chars).
- [ ] User must accept Terms of Service and Privacy Policy via a checkbox before completing registration.
- [ ] After registration, user lands on the Home screen and can immediately create requests or offers.
- [ ] Profile screen shows: display name, photo, bio, average rating, total tasks requested, total tasks provided, and join date.
- [ ] User can edit display name, photo, bio, and notification preferences from Profile settings.
- [ ] Duplicate phone number registration is rejected with a clear error message.
- [ ] User session persists via JWT; re-authentication is not needed until token expiry.

### Dependencies

- SMS OTP provider integration (Twilio or local provider).
- Laravel backend with JWT authentication (Sanctum or Tymon JWT).
- Supabase `users` table and RLS policies.

### Risks and Mitigations

| Risk | Mitigation |
|------|------------|
| SMS delivery failures in certain Indonesian carriers. | Integrate with a local SMS provider (e.g., Zenziva) known for high domestic delivery rates alongside Twilio. Implement retry mechanism. |
| OTP abuse (spam requests). | Rate limit OTP requests: max 3 per phone number per 10-minute window. |

### ROI / Impact

**High.** This is the gateway to the entire platform. Zero users can engage without registration. A smooth onboarding experience directly impacts Day-1 retention.

### Notes

- Phone number masking in public profiles: only show last 4 digits (e.g., `****1234`) to other users.
- Consider social login (Google) as a post-MVP enhancement for faster onboarding.
- Profile photo should be compressed client-side before upload (max 1MB, JPEG/PNG).

---

## Feature 2: Service Request Creation (Ask)

**Priority:** P0 — Must Have

### Feature Description

Requesters can create service requests ("Asks") describing what they need, specifying location, budget cap in IDR, category, and urgency level. Published requests appear in the marketplace for Providers to discover and bid on. Requests have a lifecycle from creation through matching, completion, or expiration.

### User Story

> *As a Requester, I want to post a service request with my budget and location so that nearby Providers can see what I need and offer to help.*

### Acceptance Criteria

- [ ] Request creation form includes: title (required, max 100 chars), description (required, max 1,000 chars), category (required, selected from predefined list), location (required, GPS auto-detect or manual address input), budget cap (required, IDR 10,000–10,000,000), and urgency (required: Low / Normal / Urgent).
- [ ] Location input resolves to GPS coordinates via geocoding. Map preview confirms the location.
- [ ] Budget cap validates within the allowed range. Currency is always displayed as IDR.
- [ ] Submitting the form transitions the request to `OPEN` status and publishes it to the marketplace feed.
- [ ] Requester can save a request as `DRAFT` and publish it later.
- [ ] Requester can edit an `OPEN` request (title, description, budget, urgency) as long as no bids have been received.
- [ ] Requester can cancel an `OPEN` request at any time before accepting a bid.
- [ ] Open requests without an accepted bid expire after 24 hours. An `EXPIRED` notification is sent.
- [ ] Requester can view their active, past, and draft requests in a "My Requests" tab.
- [ ] Request cards in the marketplace display: title, category badge, location name, budget cap, urgency badge, time posted, and Requester's rating.

### Dependencies

- Feature 1 (User Registration) — user must be authenticated.
- Google Maps / Geocoding API integration for location resolution.
- Supabase `service_requests` table.
- Predefined category list managed via Admin config.

### Risks and Mitigations

| Risk | Mitigation |
|------|------------|
| Users post vague or low-quality descriptions, reducing Provider interest. | Provide guided prompts and example requests during creation. Validate minimum description length (50 chars). |
| Inappropriate or illegal task requests. | Keyword filter on submission. n8n + OpenAI moderation workflow flags suspicious content. Admin review queue for flagged posts. |
| Geocoding API costs escalate with volume. | Cache geocoding results for frequently entered addresses. Client-side GPS is free; minimize server-side geocoding. |

### ROI / Impact

**Critical.** The Ask is the core demand signal of the marketplace. Without it, there is no marketplace activity.

### Notes

- Initial predefined categories (suggested): Transportation, Delivery, Cleaning, Shopping/Errands, Tech Help, Moving/Lifting, Tutoring, Cooking, Pet Care, Other.
- Category list should be configurable by Admin without code deployment.
- Consider adding a photo attachment to requests post-MVP (helpful for tasks like repairs).

---

## Feature 3: Service Offer Creation (Provide)

**Priority:** P0 — Must Have

### Feature Description

Providers can post open service offerings ("Provides") advertising their availability, skills, and base pricing. Unlike Asks, Offers don't have an expiration — they remain active until the Provider deactivates them. Requesters can browse Offers and send task proposals directly.

### User Story

> *As a Provider, I want to list the services I can offer with my base price and service area so that Requesters who need help can find me and propose tasks.*

### Acceptance Criteria

- [ ] Offer creation form includes: title (required, max 100 chars), description (required, max 1,000 chars), category (required, from predefined list), service area (required, center point + radius in km, or named area), and base price (required, IDR, minimum 10,000).
- [ ] Provider can activate and deactivate offers at any time via a toggle.
- [ ] Active offers appear in the marketplace's "Available Providers" section.
- [ ] Offer cards display: title, category badge, service area description, base price, Provider's rating, and completed task count.
- [ ] Requesters can view an Offer's detail page and send a task proposal with: task description and offered budget.
- [ ] Provider receives a notification when a task proposal is sent for one of their Offers.
- [ ] Provider can accept, decline, or counter-propose (by suggesting a different price) on a received task proposal.
- [ ] If the Provider accepts a proposal, the system initiates the bidding/matching flow (escrow → match → chat unlock).
- [ ] Provider can view their active and inactive offers in a "My Offers" tab.
- [ ] A Provider can have a maximum of 5 active offers simultaneously (to prevent spam).

### Dependencies

- Feature 1 (User Registration).
- Feature 4 (Bidding & Acceptance) — the acceptance of a task proposal follows the same matching workflow.
- Google Maps for service area visualization.
- Supabase `service_offers` table.

### Risks and Mitigations

| Risk | Mitigation |
|------|------------|
| Low-quality or spammy offers flood the marketplace. | Limit active offers per user (5). Moderation workflow flags vague or duplicate listings. |
| Confusing UX distinction between Ask and Provide modes. | Clear UI labels, distinct icons and color coding for Ask vs. Provide. Onboarding tooltip explaining both modes. |

### ROI / Impact

**High.** Provides are the supply engine — they ensure Requesters see available help even when they haven't posted an Ask yet. Critical for marketplace liquidity.

### Notes

- The "counter-propose" flow is essentially a reverse bid. Implementation can reuse the Bid data model with a `direction` field (`requester_to_provider` vs. `provider_to_requester`).
- Service area radius should default to 5 km and max at 50 km.

---

## Feature 4: Bidding & Acceptance Workflow

**Priority:** P0 — Must Have

### Feature Description

The bidding system connects supply with demand. Providers submit bids on open Asks specifying their proposed price and estimated completion time. Requesters review bids, compare Providers (by price, rating, and notes), and accept the best fit. Accepting a bid triggers the escrow deposit flow and creates a confirmed match.

### User Story

> *As a Provider, I want to bid on service requests so that I can compete for tasks I'm capable of and willing to perform.*
>
> *As a Requester, I want to review and compare bids so that I can choose the best Provider for my task.*

### Acceptance Criteria

- [ ] A Provider can submit a bid on any `OPEN` request they didn't create.
- [ ] Bid form includes: proposed price (required, must be ≤ the request's budget cap), estimated completion time (required, free-text), and optional note (max 500 chars).
- [ ] A Provider cannot submit more than one bid per request.
- [ ] Requester receives a real-time notification for each incoming bid.
- [ ] Requester can view all bids on their request in a list sorted by: price (low to high), Provider rating (high to low), or time submitted (newest first).
- [ ] Each bid card shows: Provider's name, photo, rating, completed task count, proposed price, estimated time, and note.
- [ ] Requester taps "Accept" on a bid to initiate escrow.
- [ ] Upon acceptance, the request status transitions from `OPEN` → `MATCHED`. All other pending bids are automatically declined with a notification.
- [ ] A Provider can withdraw their bid at any time before the Requester accepts it.
- [ ] If a bid is declined (manually or auto-declined), the Provider is notified.
- [ ] Race condition prevention: if two Requesters somehow accept simultaneously (edge case with task proposals), only the first acceptance succeeds.

### Dependencies

- Feature 2 (Service Request) — bids are placed on Asks.
- Feature 5 (Escrow Payment) — accepting a bid triggers escrow.
- Supabase `bids` table with appropriate indexes.
- Database-level locking for bid acceptance to prevent race conditions.

### Risks and Mitigations

| Risk | Mitigation |
|------|------------|
| Providers submit unrealistically low bids to win, then demand more later. | Escrow locks the agreed price. If the Provider doesn't perform, the Requester can dispute and get a refund. Low-quality Providers accumulate bad ratings. |
| Too many bids overwhelm the Requester. | Default sort by "recommended" (combination of price and rating). Limit visible bids to 20 with "show more" pagination. |
| No bids received on a request. | Notify the Requester after 6 hours with no bids, suggesting they increase their budget or adjust description. Request expires after 24 hours. |

### ROI / Impact

**Critical.** This is the core matching mechanism. The quality and speed of this workflow directly determines whether users perceive the platform as valuable.

### Notes

- "Instant accept" option (post-MVP): allow Requesters to set an auto-accept price threshold, instantly matching with the first bid at or below that price.
- Analytics: track bid-to-accept conversion rate and average bids per request.

---

## Feature 5: Escrow Payment System

**Priority:** P0 — Must Have

### Feature Description

The escrow system is the financial backbone of Jokikan. When a Requester accepts a bid, the platform prompts them to deposit the agreed amount. Funds are held in escrow until the Requester confirms the task is complete, at which point the platform deducts its commission and releases the remainder to the Provider. This builds trust between strangers conducting real-world transactions.

### User Story

> *As a Requester, I want my payment to be held safely until the task is done, so I know I won't lose money if the Provider doesn't deliver.*
>
> *As a Provider, I want to know the payment is already secured before I start working, so I'm guaranteed to get paid for completed work.*

### Acceptance Criteria

- [ ] After accepting a bid, the Requester is taken to a payment screen showing the agreed amount and available payment methods.
- [ ] Supported payment methods: bank transfer (virtual account), and e-wallets (GoPay, OVO, Dana).
- [ ] The system creates a payment request via the payment gateway (Midtrans primary) and displays payment instructions or redirects to the e-wallet app.
- [ ] Upon successful deposit, the transaction status transitions to `HELD`. Both parties are notified. Chat is unlocked.
- [ ] If the deposit fails or is not completed within 30 minutes, the match is rolled back. The request returns to `OPEN` with the accepted bid remaining valid for an additional 30 minutes.
- [ ] When the Requester confirms task completion, the platform calculates: `provider_payout = amount - (amount × 0.10)`. The 10% fee is the platform commission.
- [ ] The payout is initiated to the Provider's registered bank account or e-wallet via the payment gateway's disbursement API.
- [ ] If the Requester does not confirm or dispute within 48 hours of the Provider marking the task complete, escrow is auto-released to the Provider.
- [ ] The Requester can view a receipt/transaction summary showing: amount deposited, platform fee, Provider payout, and transaction status.
- [ ] All payment operations are idempotent to prevent double charges or double payouts.
- [ ] Payment gateway webhook events are validated (signature verification) to prevent spoofing.
- [ ] Failed payouts are queued for automatic retry (max 5 attempts over 24 hours). Admin is alerted after final failure.

### Dependencies

- Feature 4 (Bidding & Acceptance) — escrow is triggered by bid acceptance.
- Midtrans (primary) or Xendit (fallback) payment gateway integration.
- Supabase `transactions` table.
- Webhook endpoint on Laravel to receive payment status callbacks.
- Provider's payout destination (bank account or e-wallet registered in profile).

### Risks and Mitigations

| Risk | Mitigation |
|------|------------|
| Payment gateway downtime during peak hours. | Dual gateway integration (Midtrans + Xendit). Implement circuit-breaker pattern: if primary gateway fails 3 consecutive requests, switch to fallback automatically. |
| Payout failures leave Providers unpaid. | Robust retry queue with exponential backoff. Admin dashboard shows pending payouts. Manual payout capability as last resort. |
| Chargebacks or fraudulent deposits. | Use payment gateway's built-in fraud detection. Virtual account and e-wallet payments have lower chargeback risk than credit cards (which are excluded from MVP). |
| Regulatory complexity of holding escrow funds. | Consult legal counsel on escrow licensing requirements in Indonesia. Platform may need to partner with a licensed payment institution. |

### ROI / Impact

**Critical.** Escrow is the #1 trust mechanism. Without it, users have no reason to trust a stranger with their money. It directly enables the entire transaction model.

### Notes

- The 10% commission rate is an assumption. This should be validated with business stakeholders and possibly A/B tested in beta.
- Provider payout registration (bank account details) should be collected before they can accept their first bid — prompt during onboarding or first bid attempt.
- Consider displaying a fee breakdown to the Provider upfront when they submit a bid: "If accepted, you'll receive IDR X after the 10% platform fee."
- Escrow auto-release timer (48 hours) should be configurable by Admin via feature flag.

---

## Feature 6: In-App Text Chat

**Priority:** P0 — Must Have

### Feature Description

Once a match is confirmed and escrow is deposited, a real-time text chat channel opens between the Requester and Provider. Chat is the primary coordination tool for task details, location sharing, timing, and updates. It is intentionally limited to text in MVP to reduce complexity.

### User Story

> *As a matched Requester or Provider, I want to chat in real-time with my counterpart so that we can coordinate the details and logistics of the task.*

### Acceptance Criteria

- [ ] A chat room is automatically created when a transaction reaches `HELD` (escrow deposited) status.
- [ ] Only the two matched parties (Requester and Provider) can access the chat room.
- [ ] Messages are delivered in real-time (< 2 seconds delivery latency, p95) via Supabase Realtime subscriptions.
- [ ] Chat UI shows: sender avatar, sender name, message text, and timestamp.
- [ ] Messages are persisted in Supabase and available on app restart.
- [ ] Chat history is retained for 30 days after task completion for dispute reference.
- [ ] If the user is not actively viewing the chat, incoming messages trigger a push notification.
- [ ] System sends a notification if a chat message contains detected contact information patterns (phone numbers, emails, social media handles). The message is delivered but flagged internally for review.
- [ ] Chat input supports text only (no image, file, or voice note attachments in MVP).
- [ ] Chat shows system messages for key events: "Task marked as complete by Provider", "Escrow released", "Dispute raised".
- [ ] Empty state: if no messages yet, show a prompt like "Say hello and coordinate the task details!"

### Dependencies

- Feature 5 (Escrow Payment) — chat unlocks after escrow is confirmed.
- Supabase Realtime for WebSocket subscriptions.
- Supabase `chat_rooms` and `chat_messages` tables with RLS policies.
- Firebase Cloud Messaging for background message notifications.

### Risks and Mitigations

| Risk | Mitigation |
|------|------------|
| Supabase Realtime connection drops on unstable mobile networks. | Implement reconnection logic with exponential backoff in Flutter client. Queue messages locally and sync on reconnect. |
| Users exchange contact info to bypass platform fees. | Regex-based detection of phone numbers, emails, and social handles. Flagged messages are silently logged for Admin review. Repeated offenders receive warnings. |
| Chat becomes the channel for harassment or abuse. | Report button on each message. Reported messages are queued for Admin review. Block user option available from chat screen. |

### ROI / Impact

**High.** Chat is essential for task coordination. Without it, users would need to exchange contact info (which we explicitly want to prevent). It also serves as an evidence trail for disputes.

### Notes

- Message ordering: use server-side timestamps to prevent out-of-order display.
- Typing indicators are a nice-to-have for post-MVP.
- Read receipts are deferred to post-MVP to reduce complexity.
- Consider a character limit per message (e.g., 2,000 chars) to prevent abuse.

---

## Feature 7: Automated Notifications

**Priority:** P1 — Should Have

### Feature Description

The notification system keeps users informed about critical lifecycle events. Notifications are delivered through two channels: in-app push notifications (FCM) and WhatsApp messages (via n8n + Evolution API). Push notifications cover all events; WhatsApp is reserved for high-priority transactional alerts.

### User Story

> *As a user, I want to be notified immediately when something important happens (new bid, bid accepted, task completed) so that I can respond promptly and the workflow progresses smoothly.*

### Acceptance Criteria

- [ ] The following events trigger notifications:

| Event | Push (FCM) | WhatsApp |
|-------|:----------:|:--------:|
| New bid on your request | ✅ | ❌ |
| Your bid was accepted | ✅ | ✅ |
| Your bid was declined | ✅ | ❌ |
| Escrow deposit confirmed | ✅ | ✅ |
| New chat message (app backgrounded) | ✅ | ❌ |
| Task marked complete by Provider | ✅ | ✅ |
| Escrow released / refunded | ✅ | ✅ |
| Request expired (no bids) | ✅ | ❌ |
| Dispute raised | ✅ | ✅ |
| Dispute resolved | ✅ | ✅ |
| Task proposal received (for Offers) | ✅ | ❌ |

- [ ] Push notifications include: title, body text, and deep link to the relevant screen in the app.
- [ ] WhatsApp messages are templated and include key details (task title, amount, status).
- [ ] Users can enable/disable WhatsApp notifications from Profile settings. Push notifications cannot be disabled at the app level (OS-level control only).
- [ ] Notification history is accessible from an in-app Notifications tab, showing all past notifications in reverse chronological order.
- [ ] Unread notification count is displayed as a badge on the Notifications tab icon.
- [ ] Push notification delivery uses FCM topics or individual device tokens.
- [ ] n8n workflows handle WhatsApp message dispatch, including template selection and throttling.

### Dependencies

- Firebase Cloud Messaging SDK integrated in Flutter.
- n8n workflows configured with Evolution API connection.
- Evolution API instance running and connected to a WhatsApp account.
- Supabase `notifications` table for in-app notification history.

### Risks and Mitigations

| Risk | Mitigation |
|------|------------|
| Evolution API (WhatsApp) instability or account ban. | WhatsApp is a supplementary channel. All critical notifications also go via FCM push. If Evolution API fails, n8n workflow logs the failure and skips WhatsApp silently. |
| Notification fatigue if too many events are sent. | Batch low-priority notifications (e.g., combine multiple declined bids into one). Respect user's WhatsApp opt-out preference. |
| FCM token refresh issues causing missed notifications. | Implement token refresh logic on app startup. Server-side stale token cleanup based on FCM error responses. |

### ROI / Impact

**High.** Timely notifications directly impact marketplace velocity — faster responses mean faster task matching and completion. WhatsApp notifications in particular have very high open rates in Indonesia.

### Notes

- WhatsApp message templates must be pre-approved if using the official Business API. Since we're using Evolution API (unofficial), template approval is not required, but message formatting should still be professional.
- Consider adding notification preferences per event type in post-MVP (e.g., "Don't notify me for declined bids").
- Notification deep links: each notification should open the relevant screen (task detail, chat, transaction summary).

---

## Feature 8: Rating & Review System

**Priority:** P1 — Should Have

### Feature Description

After a task is completed (or a dispute is resolved), both parties are invited to rate and review each other. Ratings are the primary trust signal in the absence of formal identity verification. The aggregate rating is prominently displayed on user profiles and bid cards, influencing future matching decisions.

### User Story

> *As a Requester who just had a task completed, I want to rate and review the Provider so that future Requesters can make informed decisions.*
>
> *As a Provider, I want to rate the Requester so that future Providers know what to expect.*

### Acceptance Criteria

- [ ] After task completion confirmation (or dispute resolution), both Requester and Provider receive a prompt to leave a rating and review.
- [ ] Rating is required: 1–5 stars (whole numbers only). Review text is optional (max 500 chars).
- [ ] A user can only submit one rating per transaction. Ratings cannot be edited after submission.
- [ ] Ratings are "blind" — neither party can see the other's rating until both have submitted, or until 72 hours have passed (whichever comes first). This prevents retaliatory ratings.
- [ ] After the blind period, reviews are publicly visible on the reviewed user's profile.
- [ ] User profile displays: aggregate average rating (to one decimal place) and total number of reviews.
- [ ] Average rating is displayed on bid cards and offer cards alongside the user's name and photo.
- [ ] Admin can hide or remove reviews that violate community guidelines (harassment, spam, irrelevant content).
- [ ] Users with an average rating below 2.0 (after ≥ 5 completed transactions) are automatically flagged for Admin review.
- [ ] If a user doesn't submit a review within 72 hours, the window closes. The other party's review becomes visible regardless.

### Dependencies

- Feature 5 (Escrow Payment) — reviews are triggered after task completion / escrow release.
- Supabase `reviews` table.
- Aggregate rating calculation (can be maintained via a database trigger or application-level update).

### Risks and Mitigations

| Risk | Mitigation |
|------|------------|
| Retaliatory ratings (e.g., giving 1 star because the other party did). | Blind rating window: neither party sees the other's rating until both submit or 72 hours pass. |
| Fake reviews via collusion (friends rating each other). | Monitor for patterns: repeated transactions between the same two users. Flag for Admin review if detected. |
| New users have no ratings, making them less competitive. | Display "New User" badge for users with < 3 ratings. Sort options allow filtering by "newest" to give new Providers visibility. |

### ROI / Impact

**High.** Ratings are the trust currency of the platform: They replace formal verification in MVP. A robust rating system directly reduces risk for both Requesters and Providers.

### Notes

- Consider a "rate later" reminder notification sent 12 hours after task completion if the user hasn't rated yet.
- Post-MVP enhancement: category-specific ratings (e.g., punctuality, quality, communication).
- The rating prompt should be full-screen to maximize submission rates (modal, not a dismissible banner).

---

## Feature Summary Matrix

| # | Feature | Priority | Effort Estimate | Dependencies | Launch Blocker? |
|---|---------|----------|----------------|--------------|:---------------:|
| F1 | User Registration & Profile | P0 | 1–2 weeks | SMS provider, Supabase | ✅ |
| F2 | Service Request (Ask) | P0 | 1–2 weeks | F1, Maps API, Supabase | ✅ |
| F3 | Service Offer (Provide) | P0 | 1–2 weeks | F1, Maps API, Supabase | ✅ |
| F4 | Bidding & Acceptance | P0 | 1–2 weeks | F2, F3, Supabase | ✅ |
| F5 | Escrow Payment | P0 | 2–3 weeks | F4, Payment Gateway | ✅ |
| F6 | In-App Text Chat | P0 | 1–2 weeks | F5, Supabase Realtime | ✅ |
| F7 | Automated Notifications | P1 | 1–2 weeks | F1–F6, FCM, n8n, Evolution API | ❌ |
| F8 | Rating & Review | P1 | 1 week | F5, Supabase | ❌ |

> **Total estimated effort:** 8–14 weeks for a team of 2–3 developers (1 Flutter, 1 Laravel, 1 DevOps/infra).

---

## Recommended Build Order

The following build sequence minimizes blockers and enables incremental testing:

```mermaid
gantt
    title Jokikan MVP Build Sequence
    dateFormat  YYYY-MM-DD
    axisFormat  %b %d

    section Foundation
    Infrastructure Setup (Docker, Nginx, Supabase)  :infra, 2026-04-21, 5d
    Laravel Project Scaffold & Auth                  :auth, after infra, 5d
    Flutter Project Scaffold & Navigation            :flutter, 2026-04-21, 5d

    section Core Features
    F1 - User Registration & Profile   :f1, after auth, 10d
    F2 - Service Request (Ask)         :f2, after f1, 7d
    F3 - Service Offer (Provide)       :f3, after f1, 7d
    F4 - Bidding & Acceptance          :f4, after f2, 7d

    section Money & Communication
    F5 - Escrow Payment                :f5, after f4, 14d
    F6 - In-App Text Chat              :f6, after f5, 7d

    section Trust & Engagement
    F7 - Automated Notifications       :f7, after f6, 7d
    F8 - Rating & Review               :f8, after f5, 5d

    section Launch Prep
    Integration Testing & Bug Fixes    :test, after f7, 10d
    Alpha Testing                      :alpha, after test, 7d
```

---

## Post-MVP Feature Roadmap (Prioritized Backlog)

The following features are explicitly out of scope for MVP but represent the prioritized backlog for subsequent releases:

| Priority | Feature | Rationale for Deferral |
|----------|---------|----------------------|
| P1 | In-app wallet / balance top-up | Adds payment flexibility but introduces regulatory complexity. |
| P1 | Photo/media attachments in chat | Useful for task evidence but increases storage and moderation needs. |
| P1 | Advanced search & filters | GPS-radius search, category filters, price range. MVP relies on simple feed browsing. |
| P2 | Provider portfolio / media gallery | Providers showcase past work. Valuable but not essential for launch. |
| P2 | Social login (Google, Apple) | Faster onboarding alternative to phone + OTP. |
| P2 | In-app voice notes | Quicker communication for users uncomfortable typing. |
| P2 | AI-assisted pricing suggestions | Suggest fair prices based on historical data. Requires sufficient transaction volume. |
| P3 | Formal identity verification (KYC) | Manual document upload + Admin review. Important for trust at scale. |
| P3 | Recurring / scheduled tasks | Repeat bookings for regular services. Adds billing and scheduling complexity. |
| P3 | AI-based matchmaking | Auto-suggest best Providers based on ratings, proximity, and past performance. |
| P3 | Multi-language support | Beyond Bahasa Indonesia + English. |

---

## Success Criteria for MVP Launch

The MVP is considered successful if, within 60 days of Open Beta launch:

| Metric | Target |
|--------|--------|
| Registered users | ≥ 500 |
| Completed transactions | ≥ 100 |
| Transaction completion rate | ≥ 80% (of matched tasks) |
| Average time to first bid | ≤ 15 minutes (in active areas) |
| Dispute rate | ≤ 5% of completed transactions |
| Average user rating | ≥ 4.0 stars |
| App crash rate | ≤ 1% of sessions |
| Critical bug count (P0/P1) | 0 open at launch |
