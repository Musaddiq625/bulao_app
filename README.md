# Bulao AI: Autonomous Agentic Service Coordination Platform

**Voice AI agent** for bookings and workflow automation — LLM function calling, guardrails, dynamic database queries and Google Maps integration in Flutter with Groq inference. Regional Finalist (top 3% national) at the AISeekho Google Antigravity hackathon.

### Hackathon Submission Document — Challenge 2: AI Service Orchestrator for the Informal Economy
**Team Member email:** mudasir7t1@gmail.com

---

## 📌 1. Project Overview & Positioning Statement
**Bulao AI** is a **Fully Autonomous, AI-Powered Service Coordination Platform** optimized for the informal service economy of Pakistan. Moving beyond standard directories and manual search lists, Bulao AI implements a complete end-to-end autonomous service lifecycle. It manages natural language multi-lingual discovery, voice-transcription matching, dynamic PK pricing, slot availability matching, double-booking prevention, atomic rescheduling, and dispute handling.

The platform is designed around the **Google Antigravity Think-Act-Observe orchestration model**, empowering the central AI agent with complete control over reasoning loops, visual Generative UI (GenUI) generation, and real-time execution tracking.

---

## 📱 2. Three-Sided Platform Ecosystem

Unlike simple prototypes, Bulao AI is a production-grade **three-sided portal** supporting Customers, Service Providers, and Administrators in a single codebase:

```text
                  ┌──────────────────────────────┐
                  │      Role Selection View     │
                  └──────────────┬───────────────┘
                                 │
         ┌───────────────────────┼───────────────────────┐
         ▼                       ▼                       ▼
┌──────────────────┐   ┌──────────────────┐   ┌──────────────────┐
│  Customer Portal │   │  Provider Portal │   │   Admin Portal   │
│  (used_dashboard)│   │  (provider_dash) │   │  (admin_dashboard│
└────────┬─────────┘   └────────┬─────────┘   └────────┬─────────┘
         │                      │                      │
         ├─► AI Agent Chat      ├─► Availability Slots ├─► Provider Metrics
         ├─► Siri Orb Voice     ├─► Booking Details    ├─► Booking Oversight
         ├─► Map Geolocator     ├─► Active Services    ├─► Dispute Manager
         └─► Dispute Filings    └─► Dispute Responses  └─► Stats Dashboard
```

### A. Customer Portal (`used_dashboard`)
*   **Conversational AI Assistant:** Guides customers through the service cycle without rigid form-filling.
*   **GenUI Interface:** Renders dynamic provider recommendation widgets (`ProviderCard`), custom receipts (`ReceiptCard`), and button wraps.
*   **Microphone & voice-transcription input:** Features a premium voice recording sheet animated with a high-fidelity **Siri Orb visualizer** for natural speech coordination.
*   **Map Geolocator:** Seamlessly coordinates with the device maps (`choose_from_map`) to lock coordinates for nearby discovery.

### B. Service Provider Portal (`provider_dashboard`)
*   **Active Service View:** Displays in-progress bookings, address coordinates, complexity grades, and customer details.
*   **Availability Management:** Provides an interactive interface to configure days (Monday–Sunday) and hourly slots (`from` / `to` times) synced directly in Firestore.
*   **Dispute Responses:** Lets providers see dispute cases assigned to them and respond to complaints contextually.

### C. Admin Portal (`admin_dashboard`)
*   **Booking Oversight View:** Shows active, cancelled, completed, and disputed bookings across Pakistan in real-time.
*   **Provider Performance Monitoring:** Aggregates metrics (ratings, cancellation rates, on-time scores, total reviews) to maintain service safety.
*   **Dispute Resolution Panel:** Assigns dispute tickets, handles refunds, and scales escalations.

---

## 🎙️ 3. Siri Orb Multimodal Voice Input (Groq Whisper Integration)
To serve informal workers who may prefer speaking over typing, Bulao AI implements a **multimodal voice transcription pipeline**:
- **Whisper Integration:** Transcribes raw client voice messages using Groq's **Whisper-large-v3-turbo** model.
- **Transliteration Security Prompts:** The transcribing model runs under a strict prompt instructing it to prevent Devanagari (Hindi) script outputs, returning only clean Roman Urdu, Urdu script, or English depending on how the user spoke.
- **Siri Orb Painter:** Uses a custom visualizer (`siri_orb_painter.dart`) to paint real-time wave oscillations on the client screen during audio capture.

---

## 🤖 4. Autonomous Agents & Antigravity Role
Google Antigravity serves as the primary orchestrator, managing intent, matching factors, scheduling, and tool calls:

1.  **Fast Router Sub-Agent (`isQueryValid`):** A lightweight classifier running on Gemini 3.1 Flash-Lite. It analyzes user messages in under 300ms, filtering out out-of-scope discussions (politics, scripting) before the main session begins.
2.  **Input Normalizer Agent (`normalizeInput`):** Auto-detects Devanagari text and translates it contextually to Urdu script to preserve linguistic alignment.
3.  **Active Slot-Filling Agent:** Gathers required details (category, day, urgency) step-by-step, blocking guessing or database hallucination.
4.  **Generative UI (GenUI) Layout Planner:** Dynamically generates visual JSON widgets (`ProviderCard`, `ReceiptCard`) that render directly inside the Flutter chat list, providing the AI with absolute agency over the interface.

---

## ⚙️ 5. Intelligent Match-Making & Dynamic Pricing

Bulao AI dynamically scores and coordinates providers using six distinct factors:
1.  **Proximity & Travel Geofencing:** Utilizes spatial coordinates from the map picker to analyze exact distances (`distance_km`) and travel delays (`estimated_travel_time_mins`).
2.  **Strict Slot Availability Matching:** Reconciles the booking weekday with the provider's active calendar data. The agent will never book off-hours or make assumptions.
3.  **Provider Trust & Score Indexing:** Computes an aggregated score based on historical ratings, total reviews, `reliabilityScore` (completion rate), and `cancellationRate`.
4.  **Urgency & Surge Pricing:** Bookings marked as "High Urgency" automatically apply a **30% surge fee** to the base price.
5.  **Complexity Surcharges:** Evaluates task descriptions and classifies the job as `basic` (base rate), `intermediate` (adds 50% hourly rate), or `complex` (adds 100% hourly rate).
6.  **Loyalty System Discounting:** Repeat customers with past bookings automatically receive a **5% loyalty discount** on their final estimated totals.

---

## 🛠️ 6. The Autonomous Toolset (13 Specialized Tools)

The agent coordinates databases and device features through a robust, registered toolset:

- `find_providers`: Geofenced query returning provider credentials, rating profiles, and weekly working slots.
- `calculate_price_quote`: Multi-factor dynamic pricing calculator (base, complexity, travel, surge, loyalty).
- `book_service`: Schedules a new service booking in Firestore.
- `check_booking_conflicts`: Detects overlapping appointments within the user's active booking calendar.
- `switch_booking`: Atomic migration tool that cancels a conflicting job and registers a new provider booking in a single database transaction.
- `cancel_booking`: Safely cancels a scheduled booking.
- `complete_service_and_rate`: Marks a job as finished and updates provider ratings.
- `record_switch_feedback`: Captures and logs customer reasoning (e.g., lower price, better rating) after a provider switch.
- `request_user_location`: Opens the native interactive map picker.
- `get_recent_bookings`: Contextually retrieves the user's last 5 bookings to resolve disputes or cancellations without ever asking for a Booking ID.
- `get_current_time`: Fetches local system time (PK Offset) to accurately translate relative terms like "tomorrow" or "next Monday".
- `trigger_confetti`: Invokes a celebratory particles animation on the client screen upon scheduling success.

---

## 📊 7. Database Entity Schemas

### A. Provider Schema
```json
{
  "uid": "String (Unique identifier)",
  "name": "String (Full name)",
  "rating": "Double (1.0 - 5.0)",
  "reliabilityScore": "Double (0.0 - 100.0, AI-calculated completion rate)",
  "onTimeScore": "Double (0.0 - 100.0, punctuality rate)",
  "totalReviews": "Integer (Review count)",
  "cancellationRate": "Double (Percentage of jobs cancelled by provider)",
  "basePrice": "Double (Call-out PKR base rate)",
  "hourlyRate": "Double (PKR hourly cost for complex tasks)",
  "latitude": "Double (Geographic coordinates)",
  "longitude": "Double (Geographic coordinates)",
  "categories": "List<String> (e.g., [\"plumber\", \"acTechnician\"])",
  "availability": [
    {
      "day": "String (e.g., \"Monday\")",
      "from": "String (e.g., \"09:00\")",
      "to": "String (e.g., \"17:00\")"
    }
  ]
}
```

### B. Booking Schema
```json
{
  "bookingId": "String (Unique Booking ID)",
  "userId": "String (Customer UID)",
  "providerId": "String (Provider UID)",
  "serviceName": "String (Category type description)",
  "status": "String (confirmed, completed, cancelled, disputed)",
  "address": "String (Physical address)",
  "scheduledAt": "Timestamp (ISO8601)",
  "createdAt": "Timestamp",
  "hasDispute": "Boolean"
}
```

---

## 🛡️ 8. Robustness Evidence & Failovers
Bulao AI was engineered specifically to handle real-world operational errors and recover seamlessly:

1.  **Low-Confidence / Misspelled Input Fallback:** When a query is highly ambiguous, the agent asks single clarifying questions and regenerates contextual selection buttons instead of proceeding blindly.
2.  **Scheduling Overlaps & Traveling Buffers:** When a booking is submitted, the matching logic enforces a **90-minute safety buffer** (60 min job time + 30 min travel gap). If a collision occurs, it rejects the booking and suggests two conflict-free slots.
3.  **Atomic Switch Recovery & Lock-in Window:** Enforces a **120-minute cancellation lock-in**. If a conflict is discovered:
    - *If conflict starts in >= 120 minutes:* Explains the overlap and allows the user to click a GenUI button to atomically swap providers (canceling the old and booking the new).
    - *If conflict starts in < 120 minutes:* Politely blocks cancellation and suggests double-booking with `ignoreConflicts: true` or picking a clean slot.
4.  **Automatic Stable API Failover:** If the primary preview model gets rate-limited, the `AiService` catches the 429/503 error, preserves active chat history turns, and seamlessly fails over to a stable, highly optimized `gemini-2.5-flash` model.
5.  **Language Conversions:** Detects Hindi script inputs and translates them to Urdu script inside the `normalizeInput` agent.

---

## 📈 9. Cost, Latency, & 10x/100x Scalability Discussion

### Latency Estimates
- **Stateless Router Classification:** ~300ms.
- **Main Agent Intent Stream:** Under 2 seconds (uses token streaming, meaning the client receives immediate visual feedback as typing starts).
- **Tool Calling Database Commits:** ~200ms.

### Operational Cost Estimate (per Booking)
- **Token Input:** ~3,000 tokens (System instruction + context history).
- **Token Output:** ~300 tokens (Text + JSON GenUI block).
- **Pricing on Gemini 3.1 Flash-Lite:** Input ($0.075 / M tokens), Output ($0.30 / M tokens).
- **Estimated Cost per Complete Booking Lifecycle:** **Less than $0.001 USD** (under PKR 0.30). This makes Bulao AI incredibly cost-effective for large-scale operations.

### 10x/100x Scaling Strategy
To handle traffic spikes to 100,000+ simultaneous bookings, Bulao AI's architecture utilizes:
*   **Stateless Pre-Filtering:** The stateless router stops invalid traffic before launching expensive Chat Sessions, reducing API consumption by 30%.
*   **Geohash Pre-Filtering:** Firestore utilizes spatial index matching so distance queries only pull documents within the local geohash range, bypassing high-cost database lookups.
*   **Firestore Connection Offloading:** Write operations (like switch feedback logs) run asynchronously to optimize client-side responsive performance.

---

## ⚖️ 10. Baseline Comparison: Non-Agentic vs Bulao AI

| Operational Feature | Traditional Database Systems | Bulao AI (Agentic System) |
| :--- | :--- | :--- |
| **Provider Discovery** | Static listing sorted strictly by distance. | Multilingual conversational ranking evaluating ratings, cancel rates, and reliability. |
| **Pricing Calculation** | Flat price sheets that fail to match complexity. | Complexity, surge, distance, and loyalty calculations bundled inside a clean `ReceiptCard`. |
| **Calendar Clashes** | Overlap check fails or lets manual double-bookings occur. | Proactive conflict verification with 90-minute buffers and alternate slot suggestions. |
| **Cancellation Disputes** | Hard rejections or complex refund forms. | Conversational, atomic provider-switching with post-cancel feedback loops. |
| **AI Transparency** | Hidden background API calls (Black box). | Real-time `AgentActivityController` trace rendering reasoning steps visually in the chat. |

---

## ⏳ 11. Assumptions & Safety/Privacy Note
- **Timezone Awareness:** The agent executes relative time calculations (e.g., "tomorrow morning") by calling the system timezone metadata context (`get_current_time`), translating it relative to UTC+5 (PKT).
- **Safety Filtering:** The core model includes strict safety filters against Harassment, Hate Speech, and Dangerous Content.
- **Data Privacy:** Spatial coordinates and user addresses are transiently scoped inside active chat contexts and only written securely to authorized booking collections on Firestore—never shared with external LLM third parties.

---

## 🚀 12. Setup & Installation Instructions

### Prerequisites
- Flutter SDK (v3.19.0 or later)
- Android Studio / Android SDK (for APK compiling)
- Authorized Firebase Console Project with Firestore enabled

### Setup Steps
1.  **Clone & Initialise:**
    ```bash
    flutter pub get
    ```
2.  **Add Firebase Configuration:**
    Configure and export `firebase_options.dart` to the `/lib` directory, mapping the native Android credentials.
3.  **Compile & Run App:**
    ```bash
    flutter run --release
    ```
    This compiles the native optimized Android APK directly.