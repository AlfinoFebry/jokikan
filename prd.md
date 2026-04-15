# Jokikan — Product Requirements Document (PRD)

**Version:** 1.0  
**Date:** 2026-04-15  
**Status:** Draft  
**Author:** Product Team  

---

## 1. Executive Summary

Jokikan is a peer-to-peer open service marketplace platform targeting the Indonesian market. It enables hyperlocal, on-demand connections between people who need tasks done and people willing to do them — ranging from structured gigs (designated drivers, grocery runs) to unstructured favors (negotiable micro-tasks). Unlike rigid gig-economy platforms, Jokikan embraces open-ended service definitions, empowering users to define both supply and demand in their own terms.

The platform operates on a dual-mode model:

- **Ask Mode:** A Requester broadcasts a service need with a budget cap and location.
- **Provide Mode:** A Provider advertises availability for tasks, priced by difficulty.

A single user account can operate in both modes seamlessly, creating a fluid and inclusive marketplace.

---

## 2. Goals

| # | Goal | Success Metric |
|---|------|----------------|
| G1 | Launch a functional two-sided marketplace for hyperlocal micro-tasks in Indonesia. | ≥ 500 registered users within 60 days of launch. |
| G2 | Enable frictionless task posting and acceptance workflows. | Average time from request creation to first bid ≤ 10 minutes in active areas. |
| G3 | Build trust through escrow payments and a post-task rating system. | ≥ 80% of completed transactions receive a rating. |
| G4 | Achieve reliable real-time communication between matched users. | Chat message delivery latency < 2 seconds (p95). |
| G5 | Establish a sustainable revenue model through platform transaction fees. | Platform commission collected on ≥ 95% of completed transactions. |

## 3. Non-Goals

| # | Non-Goal | Rationale |
|---|----------|-----------|
| NG1 | AI-based pricing suggestions or smart matchmaking. | Deferred to post-MVP to reduce complexity; manual browsing and bidding suffice initially. |
| NG2 | In-app voice or video calling. | Text chat is adequate for task coordination in MVP; voice/video adds significant infrastructure cost. |
| NG3 | Advanced background checks or identity verification beyond basic KYC. | Community ratings and reviews are the trust mechanism for MVP; formal verification is a post-MVP enhancement. |
| NG4 | Recurring subscription services or scheduled bookings. | MVP focuses on one-off, on-demand tasks. Recurring models introduce billing complexity. |
| NG5 | Multi-currency or international expansion. | Platform operates exclusively in IDR for the Indonesian market at launch. |
| NG6 | Desktop or web application. | Mobile-first strategy; Flutter cross-platform app covers iOS and Android. |

---

## 4. User Roles

### 4.1 Requester

A person who needs a task done. They create service requests ("Asks") specifying what they need, where, when, and the maximum they're willing to pay.

**Capabilities:**
- Create, edit, and cancel service requests.
- Browse incoming bids from Providers.
- Accept a bid, triggering escrow deposit.
- Communicate with the matched Provider via in-app chat.
- Confirm task completion and release escrow funds.
- Rate and review the Provider.
- Raise a dispute if the task was not completed satisfactorily.

### 4.2 Provider

A person willing to perform tasks. They can either bid on existing requests or post open service offerings ("Provides") advertising their availability.

**Capabilities:**
- Browse and filter available service requests.
- Submit bids on requests with proposed pricing and notes.
- Create open service offerings with base pricing and description.
- Communicate with the matched Requester via in-app chat.
- Mark a task as completed from their side.
- Rate and review the Requester.
- Raise a dispute if there is a disagreement about task completion.

### 4.3 Admin

Platform operators responsible for trust, safety, and dispute resolution.

**Capabilities:**
- View and manage all users, requests, offers, and transactions.
- Moderate content (flag/remove inappropriate or illegal postings).
- Handle dispute escalations with the ability to release, refund, or split escrow funds.
- Manage user verification status.
- Access platform analytics and transaction reports.
- Suspend or ban user accounts.

> **Note:** A single user account can act as both Requester and Provider. Role context is determined by the action being performed, not by a fixed account type.

---

## 5. MVP Scope

### 5.1 In Scope

| # | Feature | Description |
|---|---------|-------------|
| F1 | User Registration & Profile | Sign-up via phone number (OTP), unified profile for both roles. |
| F2 | Service Request (Ask) | Create task requests with title, description, category, location, budget cap, and urgency. |
| F3 | Service Offer (Provide) | Post open service availability with description, base price, and service area. |
| F4 | Bidding & Acceptance | Providers bid on requests; Requesters review bids and accept one. |
| F5 | Escrow Payment | Requester's funds held in escrow upon bid acceptance; released on task completion confirmation. |
| F6 | In-App Chat | Text-based real-time messaging between matched Requester and Provider. |
| F7 | Notifications | Automated push and WhatsApp notifications for key lifecycle events. |
| F8 | Rating & Review | Mutual rating (1–5 stars) and text review after task completion. |

### 5.2 Out of Scope (Post-MVP)

- Advanced background checks and formal identity verification.
- In-app voice or video calling.
- AI-based pricing recommendations or matchmaking algorithms.
- Recurring subscription services or scheduled tasks.
- Multi-language support beyond Bahasa Indonesia and English.
- Desktop/web client.
- In-app wallet or balance top-up system.
- Provider portfolio or media gallery.

---

## 6. User Flows

### 6.1 Registration & Onboarding

```mermaid
flowchart TD
    A[Open App] --> B[Enter Phone Number]
    B --> C[Receive OTP via SMS]
    C --> D[Verify OTP]
    D --> E[Create Profile<br/>Name, Photo, Bio]
    E --> F[Accept Terms of Service]
    F --> G[Home Screen]
```

### 6.2 Service Request Lifecycle (Ask Flow)

```mermaid
flowchart TD
    R1[Requester creates Ask] --> R2[Ask published to marketplace]
    R2 --> R3{Providers browse & bid}
    R3 --> R4[Requester reviews bids]
    R4 --> R5[Requester accepts a bid]
    R5 --> R6[Escrow payment initiated]
    R6 --> R7{Payment successful?}
    R7 -- Yes --> R8[Match confirmed<br/>Chat unlocked]
    R7 -- No --> R9[Payment retry / Ask remains open]
    R8 --> R10[Provider performs task]
    R10 --> R11[Provider marks task complete]
    R11 --> R12[Requester confirms completion]
    R12 --> R13[Escrow released to Provider<br/>minus platform fee]
    R13 --> R14[Both parties rate & review]
    R12 -- Dispute --> D1[Dispute raised]
    D1 --> D2[Admin reviews dispute]
    D2 --> D3[Admin resolves:<br/>Release / Refund / Split]
```

### 6.3 Service Offer Lifecycle (Provide Flow)

```mermaid
flowchart TD
    P1[Provider creates Offer] --> P2[Offer listed in marketplace]
    P2 --> P3[Requester browses offers]
    P3 --> P4[Requester sends task proposal<br/>with budget]
    P4 --> P5{Provider accepts?}
    P5 -- Yes --> P6[Escrow payment initiated]
    P6 --> P7[Match confirmed<br/>Chat unlocked]
    P7 --> P8[Provider performs task]
    P8 --> P9[Completion & review flow<br/>same as Ask]
    P5 -- No --> P10[Provider declines or<br/>counter-proposes]
```

### 6.4 Dispute Resolution

```mermaid
flowchart TD
    E1[Either party raises dispute] --> E2[Task status set to DISPUTED]
    E2 --> E3[Admin notified]
    E3 --> E4[Admin reviews chat history,<br/>evidence, ratings]
    E4 --> E5{Resolution}
    E5 --> E6[Full release to Provider]
    E5 --> E7[Full refund to Requester]
    E5 --> E8[Partial split]
    E6 --> E9[Both notified of outcome]
    E7 --> E9
    E8 --> E9
```

---

## 7. Functional Requirements

### 7.1 User Registration & Profile Management

| ID | Requirement |
|----|-------------|
| FR-1.1 | Users register with a valid Indonesian phone number (+62). |
| FR-1.2 | OTP verification is required to activate the account. OTP expires after 5 minutes. |
| FR-1.3 | Users must provide a display name and optionally a profile photo and bio during onboarding. |
| FR-1.4 | Users must accept the Terms of Service and Privacy Policy before account activation. |
| FR-1.5 | Profile displays aggregate rating, number of completed tasks (as Requester and Provider), and join date. |
| FR-1.6 | Users can edit their display name, photo, bio, and notification preferences at any time. |

### 7.2 Service Request (Ask)

| ID | Requirement |
|----|-------------|
| FR-2.1 | A Requester can create a service request with: title (max 100 chars), description (max 1000 chars), category, location (GPS or manual address input), budget cap (IDR), and urgency level (Low / Normal / Urgent). |
| FR-2.2 | Location must be a valid coordinate within Indonesia. The system geocodes manual address input. |
| FR-2.3 | Budget cap must be ≥ IDR 10,000 and ≤ IDR 10,000,000. |
| FR-2.4 | Requests have statuses: `DRAFT`, `OPEN`, `MATCHED`, `IN_PROGRESS`, `COMPLETED`, `CANCELLED`, `DISPUTED`, `EXPIRED`. |
| FR-2.5 | Open requests expire after 24 hours with no accepted bid (configurable by Admin). |
| FR-2.6 | Requesters can cancel an open request at any time before accepting a bid. Cancellation after bid acceptance requires dispute flow if the Provider disagrees. |

### 7.3 Service Offer (Provide)

| ID | Requirement |
|----|-------------|
| FR-3.1 | A Provider can create an open service offer with: title, description, service category, service area (radius from a point or named area), and base price (IDR). |
| FR-3.2 | Offers remain active until the Provider deactivates or deletes them. |
| FR-3.3 | Offers display the Provider's aggregate rating and completed task count. |
| FR-3.4 | Requesters can send a task proposal to a Provider with a specific task description and offered budget. |

### 7.4 Bidding & Acceptance

| ID | Requirement |
|----|-------------|
| FR-4.1 | Providers can submit a bid on an open request with: proposed price (IDR), estimated completion time, and an optional note. |
| FR-4.2 | Bid price can be at or below the Requester's budget cap. Bids exceeding the cap are rejected by the system. |
| FR-4.3 | A Requester can view all bids on their request, sorted by price, rating, or submission time. |
| FR-4.4 | Accepting a bid transitions the request to `MATCHED` and initiates escrow. All other bids are automatically declined. |
| FR-4.5 | A Provider can withdraw their bid at any time before the Requester accepts it. |

### 7.5 Escrow Payment

| ID | Requirement |
|----|-------------|
| FR-5.1 | Upon bid acceptance, the Requester is prompted to deposit the agreed amount into escrow via a supported payment method. |
| FR-5.2 | Supported payment methods for MVP: bank transfer (virtual account) and e-wallet (GoPay, OVO, Dana). |
| FR-5.3 | Escrow funds are held by the platform and are not accessible to either party until resolution. |
| FR-5.4 | Upon Requester confirmation of task completion, escrow is released to the Provider minus the platform commission fee. |
| FR-5.5 | If the Requester does not confirm or dispute within 48 hours of the Provider marking the task complete, escrow is auto-released to the Provider. |
| FR-5.6 | The platform commission fee is **10%** of the transaction amount, deducted from the Provider's payout. |

> **Assumption:** The 10% fee is an assumed starting point. This should be validated with business stakeholders and may be adjusted based on market feedback.

### 7.6 In-App Chat

| ID | Requirement |
|----|-------------|
| FR-6.1 | Chat is unlocked only between a matched Requester and Provider after escrow deposit is confirmed. |
| FR-6.2 | Chat supports text messages only (no media, files, or voice notes in MVP). |
| FR-6.3 | Messages are delivered in real-time using Supabase Realtime subscriptions. |
| FR-6.4 | Chat history is retained and accessible for the duration of the task and 30 days after completion (for dispute reference). |
| FR-6.5 | The system detects and flags messages containing phone numbers, emails, or social media handles (anti-bypass measure). |

### 7.7 Notifications

| ID | Requirement |
|----|-------------|
| FR-7.1 | The platform sends automated notifications for: new bids on a request, bid acceptance, escrow deposit confirmation, task completion, dispute updates, and chat messages (when app is backgrounded). |
| FR-7.2 | Notifications are delivered via in-app push notifications (FCM) and WhatsApp (via n8n + Evolution API). |
| FR-7.3 | Users can configure notification preferences (enable/disable WhatsApp notifications). |
| FR-7.4 | WhatsApp notifications are sent for critical events only: bid acceptance, escrow confirmation, task completion, and dispute outcomes. |

### 7.8 Rating & Review

| ID | Requirement |
|----|-------------|
| FR-8.1 | After task completion (or dispute resolution), both Requester and Provider can rate each other (1–5 stars) and leave an optional text review (max 500 chars). |
| FR-8.2 | Ratings are displayed as an aggregate average on the user's profile. |
| FR-8.3 | A user cannot rate the same transaction more than once. |
| FR-8.4 | Reviews are publicly visible on the rated user's profile. |
| FR-8.5 | Admin can hide or remove reviews that violate community guidelines. |

---

## 8. Business Rules

| ID | Rule |
|----|------|
| BR-1 | All monetary values and transactions are denominated in Indonesian Rupiah (IDR). |
| BR-2 | The platform holds the Requester's funds in escrow upon bid acceptance. Funds are released to the Provider only upon Requester's explicit confirmation of task completion OR auto-release after 48 hours of Provider's completion claim. |
| BR-3 | The platform deducts a **10% commission fee** from the Provider's payout on every successfully completed transaction. |
| BR-4 | Users must have a verified phone number to create requests, offers, or bids. |
| BR-5 | A user cannot bid on their own request. |
| BR-6 | A request can have at most one active match at any time. |
| BR-7 | Dispute resolution is manual (Admin-mediated) in MVP. |
| BR-8 | Users with a rating below 2.0 (after ≥ 5 transactions) are flagged for Admin review and may be suspended. |
| BR-9 | Service requests involving illegal, harmful, or sexually explicit activities are prohibited and subject to immediate removal and potential account suspension. |

---

## 9. Non-Functional Requirements

| Category | Requirement | Target |
|----------|-------------|--------|
| **Performance** | API response time (p95) | ≤ 500ms |
| **Performance** | Chat message delivery (p95) | ≤ 2 seconds |
| **Performance** | App cold start time | ≤ 3 seconds on mid-range devices |
| **Availability** | System uptime | ≥ 99.5% monthly |
| **Scalability** | Concurrent users supported | ≥ 1,000 (MVP target) |
| **Scalability** | Database read/write throughput | Handle ≥ 100 writes/sec during peak |
| **Security** | Data encryption in transit | TLS 1.2+ for all API communications |
| **Security** | Data encryption at rest | AES-256 for sensitive user data and payment records |
| **Security** | Authentication | JWT with short-lived access tokens (15 min) and refresh tokens (7 days) |
| **Localization** | Language support | Bahasa Indonesia (primary), English (secondary) |
| **Compliance** | Data privacy | Compliant with Indonesian PP 71/2019 (Personal Data Protection) |
| **Observability** | Logging | Structured JSON logs with correlation IDs for all API requests |
| **Observability** | Monitoring | Health check endpoints; alerting on error rate > 1% |

---

## 10. Architecture

### 10.1 High-Level Architecture

```mermaid
graph TB
    subgraph Client
        A[Flutter Mobile App<br/>iOS & Android]
    end

    subgraph Infrastructure["AWS VPS (Ubuntu + Docker + Nginx)"]
        B[Nginx<br/>Reverse Proxy & SSL]
        C[Laravel API<br/>Business Logic]
        D[Supabase<br/>PostgreSQL + Realtime]
        E[n8n<br/>Workflow Automation]
    end

    subgraph External Services
        F[Payment Gateway<br/>Midtrans / Xendit]
        G[WhatsApp<br/>Evolution API]
        H[OpenAI API]
        I[Firebase Cloud Messaging]
        J[SMS Gateway<br/>OTP Provider]
    end

    A -->|HTTPS REST API| B
    A -->|WebSocket| D
    B --> C
    C --> D
    C --> F
    E --> D
    E --> G
    E --> H
    C --> I
    C --> J
```

### 10.2 Component Responsibilities

| Component | Responsibility |
|-----------|---------------|
| **Flutter App** | Cross-platform mobile client. Handles UI, local state, API calls, and Supabase Realtime subscriptions for chat. |
| **Nginx** | Reverse proxy, SSL termination, rate limiting, and static asset serving. |
| **Laravel API** | Core business logic, REST API endpoints, authentication (JWT), escrow state management, and payment gateway integration. |
| **Supabase (PostgreSQL)** | Primary relational database. Hosts all application data. Provides Realtime subscriptions for chat and live updates. Row Level Security (RLS) policies for data access control. |
| **n8n** | Workflow automation for notifications (WhatsApp via Evolution API), content moderation triggers, and scheduled tasks (e.g., expiring requests, auto-releasing escrow). |
| **Payment Gateway** | Processes escrow deposits and payouts. Midtrans or Xendit (primary), with the other as fallback. |
| **Evolution API** | Self-hosted WhatsApp gateway for transactional notifications. |
| **Firebase Cloud Messaging** | Push notification delivery for mobile devices. |

### 10.3 API Design Principles

- RESTful design with resource-based URLs (`/api/v1/requests`, `/api/v1/bids`).
- JSON request/response bodies.
- API versioning via URL prefix (`/api/v1/`).
- Pagination for list endpoints (cursor-based preferred).
- Consistent error response format: `{ "error": { "code": "string", "message": "string", "details": {} } }`.
- Rate limiting: 60 requests/minute per authenticated user, 10 requests/minute for unauthenticated endpoints.

---

## 11. Data Model

### 11.1 Entity Relationship Diagram

```mermaid
erDiagram
    USERS {
        uuid id PK
        string phone_number UK
        string display_name
        string avatar_url
        string bio
        decimal avg_rating
        int total_tasks_requested
        int total_tasks_provided
        string status
        timestamp created_at
        timestamp updated_at
    }
    
    SERVICE_REQUESTS {
        uuid id PK
        uuid requester_id FK
        string title
        text description
        string category
        point location
        string address
        decimal budget_cap
        string urgency
        string status
        timestamp expires_at
        timestamp created_at
        timestamp updated_at
    }

    SERVICE_OFFERS {
        uuid id PK
        uuid provider_id FK
        string title
        text description
        string category
        point service_area_center
        int service_area_radius_km
        decimal base_price
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }

    BIDS {
        uuid id PK
        uuid request_id FK
        uuid provider_id FK
        decimal proposed_price
        string estimated_time
        text note
        string status
        timestamp created_at
    }

    TRANSACTIONS {
        uuid id PK
        uuid request_id FK
        uuid bid_id FK
        uuid requester_id FK
        uuid provider_id FK
        decimal amount
        decimal platform_fee
        decimal provider_payout
        string escrow_status
        string payment_method
        string payment_gateway_ref
        timestamp escrow_deposited_at
        timestamp escrow_released_at
        timestamp created_at
    }

    CHAT_ROOMS {
        uuid id PK
        uuid transaction_id FK
        timestamp created_at
    }

    CHAT_MESSAGES {
        uuid id PK
        uuid room_id FK
        uuid sender_id FK
        text content
        boolean is_flagged
        timestamp created_at
    }

    REVIEWS {
        uuid id PK
        uuid transaction_id FK
        uuid reviewer_id FK
        uuid reviewee_id FK
        int rating
        text comment
        boolean is_visible
        timestamp created_at
    }

    DISPUTES {
        uuid id PK
        uuid transaction_id FK
        uuid raised_by FK
        text reason
        string status
        text admin_notes
        uuid resolved_by FK
        string resolution_type
        timestamp created_at
        timestamp resolved_at
    }

    NOTIFICATIONS {
        uuid id PK
        uuid user_id FK
        string type
        string channel
        text content
        jsonb metadata
        boolean is_read
        timestamp created_at
    }

    USERS ||--o{ SERVICE_REQUESTS : creates
    USERS ||--o{ SERVICE_OFFERS : creates
    USERS ||--o{ BIDS : places
    SERVICE_REQUESTS ||--o{ BIDS : receives
    BIDS ||--o| TRANSACTIONS : becomes
    SERVICE_REQUESTS ||--o| TRANSACTIONS : settles_via
    TRANSACTIONS ||--|| CHAT_ROOMS : has
    CHAT_ROOMS ||--o{ CHAT_MESSAGES : contains
    TRANSACTIONS ||--o{ REVIEWS : generates
    TRANSACTIONS ||--o| DISPUTES : may_have
    USERS ||--o{ NOTIFICATIONS : receives
    USERS ||--o{ REVIEWS : writes
    USERS ||--o{ REVIEWS : receives_as_reviewee
```

### 11.2 Key Enumerations

| Field | Values |
|-------|--------|
| `SERVICE_REQUESTS.status` | `DRAFT`, `OPEN`, `MATCHED`, `IN_PROGRESS`, `COMPLETED`, `CANCELLED`, `DISPUTED`, `EXPIRED` |
| `SERVICE_REQUESTS.urgency` | `LOW`, `NORMAL`, `URGENT` |
| `BIDS.status` | `PENDING`, `ACCEPTED`, `DECLINED`, `WITHDRAWN` |
| `TRANSACTIONS.escrow_status` | `PENDING_DEPOSIT`, `HELD`, `RELEASED`, `REFUNDED`, `SPLIT` |
| `DISPUTES.status` | `OPEN`, `UNDER_REVIEW`, `RESOLVED` |
| `DISPUTES.resolution_type` | `RELEASE_TO_PROVIDER`, `REFUND_TO_REQUESTER`, `SPLIT` |
| `USERS.status` | `ACTIVE`, `SUSPENDED`, `BANNED`, `DEACTIVATED` |

---

## 12. Integrations

| Integration | Purpose | Protocol | Provider | Critical? |
|-------------|---------|----------|----------|-----------|
| **Payment Gateway** | Escrow deposit and payout processing. | REST API + Webhooks | Midtrans (primary) / Xendit (fallback) | Yes |
| **WhatsApp Notifications** | Transactional alerts for critical events. | REST API (n8n → Evolution API) | Self-hosted Evolution API | Medium |
| **SMS OTP** | Phone number verification during registration. | REST API | Third-party SMS provider (e.g., Twilio, MSG91, or local provider) | Yes |
| **Firebase Cloud Messaging** | Push notifications for mobile app. | FCM SDK | Google Firebase | Yes |
| **OpenAI API** | Content moderation assistance (flagging inappropriate posts). Used via n8n workflows. | REST API | OpenAI | Low (MVP) |
| **Google Maps / Geocoding** | Location input, address resolution, and proximity-based search. | REST API / SDK | Google Maps Platform | Yes |
| **Supabase Realtime** | Real-time chat message delivery and live status updates. | WebSocket | Supabase (self-hosted in Docker) | Yes |

---

## 13. Analytics & Metrics

### 13.1 Key Business Metrics

| Metric | Description | Target (MVP) |
|--------|-------------|--------------|
| **DAU / MAU** | Daily and monthly active users. | Track growth trajectory. |
| **Request-to-Match Rate** | % of open requests that result in a confirmed match. | ≥ 40% |
| **Transaction Completion Rate** | % of matched tasks that reach `COMPLETED` status. | ≥ 85% |
| **Average Transaction Value** | Mean IDR amount per completed transaction. | Track baseline. |
| **Platform Revenue** | Total commission earned per period. | Track from launch. |
| **Dispute Rate** | % of transactions that result in a dispute. | ≤ 5% |
| **Average Rating** | Mean star rating across all reviews. | ≥ 4.0 |
| **Time-to-First-Bid** | Median time from request creation to first bid. | ≤ 15 minutes (active areas). |

### 13.2 Product Analytics Events

Track the following events via a lightweight analytics integration (e.g., Mixpanel, Amplitude, or custom logging):

- `user_registered`, `user_login`, `profile_updated`
- `request_created`, `request_cancelled`, `request_expired`
- `offer_created`, `offer_deactivated`
- `bid_submitted`, `bid_accepted`, `bid_declined`, `bid_withdrawn`
- `escrow_deposited`, `escrow_released`, `escrow_refunded`
- `chat_message_sent`, `chat_message_flagged`
- `review_submitted`
- `dispute_raised`, `dispute_resolved`
- `notification_sent`, `notification_opened`

---

## 14. Edge Cases & Error Handling

| # | Edge Case | Handling Strategy |
|---|-----------|-------------------|
| EC-1 | **Requester disputes task completion.** Provider claims done; Requester disagrees. | Transition task to `DISPUTED`. Escrow remains held. Admin reviews chat history, any evidence provided, and both parties' ratings. Admin resolves by releasing, refunding, or splitting escrow. Both parties are notified. |
| EC-2 | **No Providers bid on a request.** | Request expires after configurable TTL (default: 24 hours). Requester is notified and can re-post with adjusted budget or description. No escrow is involved at this stage. |
| EC-3 | **Inappropriate or illegal service request.** | Content moderation via keyword filters and OpenAI-assisted flagging (n8n workflow). Flagged posts are hidden pending manual Admin review. Users who repeatedly violate guidelines are suspended. |
| EC-4 | **Payment gateway failure during escrow deposit.** | Display a clear error message to the Requester. Retry mechanism (up to 3 attempts). If deposit fails, the match is rolled back to `OPEN` with the accepted bid still valid for 30 minutes. Provider and Requester are notified. |
| EC-5 | **Payment gateway failure during escrow release.** | Implement idempotent payout operations. Queue failed payouts for automatic retry (exponential backoff, max 5 retries over 24 hours). Alert Admin if all retries fail for manual intervention. |
| EC-6 | **Provider becomes unreachable after match.** | If no activity (chat messages or status update) from the Provider within 4 hours of match, the system sends reminder notifications. If unresponsive for 12+ hours, Requester can cancel and request a full refund. |
| EC-7 | **Users exchange contact info to bypass platform fees.** | Chat messages containing phone numbers, emails, or social media handles are flagged. Flagged patterns are logged. Repeated offenders receive warnings and eventual suspension. |
| EC-8 | **Simultaneous bid acceptance (race condition).** | Use database-level locking (SELECT FOR UPDATE) when transitioning request status to `MATCHED`. Only the first accepted bid proceeds; subsequent attempts return an error. |
| EC-9 | **User attempts to create request with insufficient escrow capability.** | Escrow deposit is only required at bid acceptance, not request creation. Payment verification happens at the deposit step. |
| EC-10 | **App crashes mid-transaction.** | All state is server-side. Client re-fetches current state on app resume. Escrow state machine is durable and recoverable. |

---

## 15. Security

### 15.1 Authentication & Authorization

| Mechanism | Details |
|-----------|---------|
| **Authentication** | Phone number + OTP for registration. JWT-based session management with short-lived access tokens (15 min) and refresh tokens (7 days). |
| **Authorization** | Role-based access control (RBAC) enforced at the API layer. Supabase RLS policies restrict row-level data access. Users can only access their own data, matched transactions, and public profiles. |
| **Admin Access** | Separate Admin panel with additional authentication (email + password + optional 2FA). Admin actions are audit-logged. |

### 15.2 Data Protection

| Area | Measure |
|------|---------|
| **In Transit** | TLS 1.2+ for all HTTP and WebSocket connections. |
| **At Rest** | AES-256 encryption for sensitive fields (phone numbers, payment tokens). PostgreSQL volume encryption on AWS. |
| **PII Handling** | Phone numbers are masked in API responses to non-Admin users (e.g., `+62***1234`). Full PII accessible only by authenticated Admins via audit-logged endpoints. |
| **Payment Data** | No raw card data stored. Payment tokenization handled entirely by the payment gateway. Platform stores only gateway references. |

### 15.3 Application Security

| Threat | Mitigation |
|--------|------------|
| **Injection (SQL, XSS)** | Laravel's Eloquent ORM + parameterized queries. Input validation and output encoding. |
| **CSRF** | Laravel CSRF middleware for any server-rendered forms. API uses JWT (token-based auth is inherently CSRF-resistant). |
| **Rate Limiting** | Nginx + Laravel rate limiting to prevent brute-force and DDoS. |
| **Secrets Management** | Environment variables managed via `.env` files. AWS Secrets Manager for production credentials. |
| **Dependency Vulnerabilities** | Regular `composer audit` and `flutter pub audit` runs in CI pipeline. |

---

## 16. Assumptions

| # | Assumption |
|---|------------|
| A1 | Users have smartphones with internet connectivity (3G or better). |
| A2 | Users have an active Indonesian phone number for registration. |
| A3 | The target launch area is a single Indonesian city (e.g., Jakarta or Surabaya) to ensure sufficient marketplace density. |
| A4 | Midtrans or Xendit will provide sandbox and production access within the development timeline. |
| A5 | WhatsApp via Evolution API is sufficiently stable for transactional notifications; SMS serves as a fallback. |
| A6 | The 10% platform commission is commercially viable and acceptable to Providers at launch. |
| A7 | Users will self-report task completion honestly in the majority of cases; the dispute mechanism handles exceptions. |
| A8 | A single AWS VPS (e.g., t3.large or equivalent) can handle MVP traffic of ≤ 1,000 concurrent users. |
| A9 | The Admin panel for MVP is a simple web dashboard (e.g., Laravel Filament or similar) rather than a full-featured back-office system. |

---

## 17. Dependencies

| Dependency | Type | Risk Level | Impact if Unavailable |
|------------|------|------------|----------------------|
| **Midtrans / Xendit** | External Service | High | Cannot process payments. Escrow system non-functional. **Mitigation:** Integrate both; use one as primary, other as fallback. |
| **Evolution API (WhatsApp)** | Self-hosted Service | Medium | WhatsApp notifications unavailable. **Mitigation:** Fall back to FCM push notifications for all events. |
| **Supabase Realtime** | Self-hosted (Docker) | Medium | Chat delivery degrades to polling. **Mitigation:** Implement polling fallback in Flutter client. |
| **Firebase Cloud Messaging** | External Service | Low | Push notifications unavailable. **Mitigation:** WhatsApp serves as alternative notification channel. |
| **Google Maps Platform** | External Service | Medium | Location services degraded. **Mitigation:** Manual address input as fallback; geocoding can be deferred. |
| **SMS OTP Provider** | External Service | High | User registration blocked. **Mitigation:** Multi-provider setup (e.g., Twilio primary, local provider backup). |
| **AWS Infrastructure** | Cloud Provider | High | Entire platform offline. **Mitigation:** Automated Docker-based deployment scripts enable migration to alternative VPS providers. |
| **OpenAI API** | External Service | Low | AI-assisted moderation unavailable. **Mitigation:** Keyword-based rule filtering as fallback; manual moderation always available. |

---

## 18. Risks & Mitigations

| # | Risk | Likelihood | Impact | Mitigation |
|---|------|------------|--------|------------|
| R1 | **Users bypass platform fees** by exchanging contact info off-platform. | High | High (revenue loss) | Chat message scanning for contact patterns. Education on platform benefits (escrow protection, dispute resolution). Gradual trust-building features (verified badges) to incentivize staying on platform. |
| R2 | **Safety incidents** during physical, real-world tasks. | Medium | Critical (legal, reputational) | Clear Terms of Service disclaiming liability. Safety guidelines and tips displayed before task start. Emergency contact feature. Post-MVP: formal identity verification, safety check-ins. |
| R3 | **Low marketplace liquidity** (insufficient Providers or Requesters). | High | High (platform unusable) | Seed the marketplace with onboarded Providers in launch city. Run promotions (waived commission, sign-up bonuses). Focus launch on a single dense urban area. |
| R4 | **Payment gateway integration delays.** | Medium | High (launch blocker) | Begin integration early. Maintain sandbox environments. Have both Midtrans and Xendit integrations ready. |
| R5 | **Regulatory risks** around gig-economy labor classification. | Low (MVP) | Medium | Monitor Indonesian labor regulations. Operate as a marketplace (platform connecting peers) rather than an employer. Legal counsel review of ToS. |
| R6 | **WhatsApp API instability** (Evolution API is unofficial). | Medium | Medium | Treat WhatsApp as a nice-to-have notification channel. FCM push notifications serve as the primary reliable channel. |
| R7 | **Single server dependency** (AWS VPS). | Medium | High | Dockerized services enable quick migration. Daily automated backups of database to S3. Documented disaster recovery procedures. |
| R8 | **Fraudulent transactions** (collusion, fake tasks). | Medium | Medium | Monitor for patterns (same users repeatedly transacting). Rate limiting on bid acceptance. Admin oversight dashboards. |

---

## 19. Rollout Considerations

### 19.1 Launch Strategy

| Phase | Scope | Duration | Focus |
|-------|-------|----------|-------|
| **Alpha** | Internal team + 20–30 invited testers. | 2 weeks | Core flow validation, bug discovery, UX feedback. |
| **Closed Beta** | 100–200 users in a single neighborhood or campus. | 4 weeks | Marketplace liquidity testing, payment flow validation, trust mechanism evaluation. |
| **Open Beta** | Single city launch (e.g., Jakarta). | 8 weeks | Growth metrics, scalability testing, operational readiness. |
| **General Availability** | Expanded to additional cities based on demand. | Ongoing | Geographic expansion, feature iteration. |

### 19.2 Launch Checklist

- [ ] Payment gateway production credentials obtained and tested.
- [ ] SSL certificates configured and verified.
- [ ] Database migrations applied and verified.
- [ ] Supabase RLS policies audited.
- [ ] Rate limiting configured on Nginx and Laravel.
- [ ] Monitoring and alerting set up (health checks, error rate, uptime).
- [ ] Automated database backup configured (daily to S3).
- [ ] WhatsApp Evolution API instance running and connected.
- [ ] n8n workflows tested end-to-end.
- [ ] Terms of Service and Privacy Policy published.
- [ ] App Store / Play Store listing prepared.
- [ ] Admin dashboard functional with dispute management capability.
- [ ] Load testing completed (simulating 500+ concurrent users).
- [ ] Incident response playbook documented.

### 19.3 Feature Flags

Use feature flags (e.g., Laravel Pennant or a simple config table) for:

- Enabling/disabling WhatsApp notifications.
- Toggling AI-assisted content moderation.
- Controlling request expiration TTL.
- Adjusting platform commission percentage.
- Enabling/disabling new categories.

---

## 20. Technical Decision Table

| Area | Recommended Tool / Library | Purpose | Required or Optional | Rationale | Fallback / Alternative | Risk / Notes |
|------|---------------------------|---------|---------------------|-----------|----------------------|--------------|
| **Mobile Framework** | Flutter (Dart) | Cross-platform mobile app (iOS & Android) | Required | Single codebase for both platforms. Strong UI toolkit. Growing ecosystem in Southeast Asia. | React Native, Native (Kotlin/Swift) | Flutter's plugin ecosystem for Indonesian payment SDKs should be validated early. |
| **Backend Framework** | Laravel (PHP 8.2+) | REST API, business logic, authentication | Required | Mature ecosystem, excellent ORM (Eloquent), built-in auth scaffolding, strong community. Team familiarity assumed. | NestJS (Node.js), Django (Python) | Ensure PHP 8.2+ for performance features. Use Octane (Swoole/RoadRunner) if request concurrency becomes a bottleneck. |
| **Database** | Supabase (PostgreSQL 15+) | Primary relational data store | Required | SQL for complex relational queries (transactions, bids, disputes). Supabase adds Realtime, auth helpers, and RLS out of the box. | Raw PostgreSQL + custom Realtime layer | Self-hosting Supabase in Docker requires operational expertise. Monitor memory usage on VPS. |
| **Real-Time Chat** | Supabase Realtime | WebSocket-based chat message delivery | Required | Integrated with the database layer. No additional service to manage. Supports channel-based subscriptions. | Pusher, Ably, Firebase Realtime Database | Supabase Realtime is less battle-tested than Pusher at scale. Implement polling fallback in client. |
| **Payment Gateway** | Midtrans | Escrow deposit and payout processing | Required | Market leader in Indonesia. Supports VA, e-wallets, and payouts. Well-documented API. | Xendit | Integrate both Midtrans and Xendit SDKs to enable rapid failover. Test payout flows thoroughly. |
| **Payment Gateway (Backup)** | Xendit | Fallback payment processing | Optional (Recommended) | Second-largest Indonesian payment platform. Provides redundancy. | Midtrans (if Xendit is primary) | Maintaining two integrations increases development effort but reduces single-provider risk. |
| **Push Notifications** | Firebase Cloud Messaging (FCM) | Mobile push notifications | Required | Industry standard. Free tier sufficient for MVP. Native Flutter plugin available. | OneSignal | Minimal risk. Well-documented. |
| **WhatsApp Messaging** | Evolution API (self-hosted) | Transactional WhatsApp notifications | Optional (Recommended) | Self-hosted avoids per-message costs of official WhatsApp Business API. Useful for high-engagement notifications. | Official WhatsApp Business API (Twilio/360dialog) | Evolution API uses unofficial WhatsApp access; risk of account bans. Do not use as sole notification channel. |
| **Workflow Automation** | n8n (self-hosted) | Notification orchestration, scheduled tasks, moderation triggers | Required | Visual workflow builder. Self-hosted = no per-execution costs. Integrates with Supabase, OpenAI, Evolution API. | Temporal, custom Laravel queues | n8n's self-hosted version needs monitoring. For simple cron jobs, Laravel's scheduler may suffice. |
| **Content Moderation** | OpenAI API (via n8n) | AI-assisted flagging of inappropriate content | Optional | Reduces manual moderation burden. Can classify text in Bahasa Indonesia. | Keyword blocklist (regex-based) | API costs scale with usage. Use sparingly; keyword filters handle obvious cases. |
| **Geocoding / Maps** | Google Maps Platform | Address resolution, proximity search, map display | Required | Most comprehensive map data for Indonesia. Well-supported Flutter plugin. | Mapbox, OpenStreetMap + Nominatim | Google Maps has per-request pricing beyond free tier. Monitor usage to avoid unexpected costs. |
| **OTP / SMS** | Twilio or local provider (e.g., Zenziva) | Phone number verification | Required | Reliable SMS delivery in Indonesia. Essential for user registration. | MSG91, Nexmo (Vonage) | Local providers may offer better delivery rates and lower costs for Indonesian numbers. Benchmark before committing. |
| **Web Server / Proxy** | Nginx | Reverse proxy, SSL termination, rate limiting | Required | Industry standard. High performance. Native Docker support. | Caddy, Traefik | Minimal risk. Team familiarity assumed. |
| **Containerization** | Docker + Docker Compose | Service orchestration on VPS | Required | Consistent environments across dev/staging/production. Easy service management. | Bare metal installation | Docker overhead is negligible on modern hardware. Simplifies deployment and rollback. |
| **CI/CD** | GitHub Actions | Automated testing and deployment pipelines | Optional (Recommended) | Free for public repos, reasonable pricing for private. Familiar to most teams. | GitLab CI, Bitbucket Pipelines | Start with basic lint + test + deploy pipeline. Expand as needed. |
| **State Management (Flutter)** | Riverpod | Client-side state management | Required | Type-safe, testable, scales well. Good Supabase integration patterns. | BLoC, Provider | Team should commit to one approach early to avoid inconsistency. |
| **HTTP Client (Flutter)** | Dio | REST API communication from Flutter | Required | Interceptor support for auth tokens, retry logic, and logging. | http package | Dio's interceptor pattern is valuable for token refresh flows. |
| **Admin Dashboard** | Laravel Filament | Back-office UI for Admin role | Optional (Recommended) | Rapid development of CRUD interfaces. Built on Laravel, so no separate stack needed. | Nova, custom Vue/React admin panel | Filament is free and actively maintained. Sufficient for MVP admin needs. |
| **Monitoring** | Sentry | Error tracking and performance monitoring | Optional (Recommended) | SDKs for both Flutter and Laravel. Free tier covers MVP volume. | Bugsnag, custom logging | Essential for debugging production issues. Install early. |
| **Logging** | Laravel Log (Monolog) + structured JSON | Application logging | Required | Built into Laravel. Structured logs enable searchability. | ELK Stack (overkill for MVP) | Write logs to files; rotate daily. Consider centralized logging post-MVP. |
| **Database Backup** | pg_dump + AWS S3 | Automated daily database backups | Required | Simple, reliable. Cron job via n8n or system crontab. | AWS RDS automated backups (if RDS is used) | Test backup restoration procedure before launch. |

---

## Appendix A: Glossary

| Term | Definition |
|------|------------|
| **Ask** | A service request posted by a Requester, describing what they need done. |
| **Provide** | An open service offer posted by a Provider, advertising their availability. |
| **Bid** | A price proposal submitted by a Provider in response to an Ask. |
| **Escrow** | A financial arrangement where the platform holds the Requester's payment until the task is confirmed complete. |
| **Match** | A confirmed pairing between a Requester and Provider after bid acceptance and escrow deposit. |
| **Platform Fee** | The commission percentage deducted from the Provider's payout on completed transactions. |
| **RLS** | Row Level Security. A PostgreSQL feature (used by Supabase) that restricts data access at the database row level. |

---

## Appendix B: Open Questions

| # | Question | Status |
|---|----------|--------|
| Q1 | What is the confirmed platform commission percentage? Document assumes 10%. | Pending business decision |
| Q2 | Which specific city will be the launch target? | Pending business decision |
| Q3 | Should the MVP support refund to original payment method, or only in-app credit? | Pending business decision |
| Q4 | What is the legal entity structure for holding escrow funds? | Pending legal review |
| Q5 | Are there specific service categories to pre-define, or is it fully free-form at launch? | Pending product decision |
| Q6 | What is the SLA expectation for Admin dispute resolution? | Pending operations decision |
