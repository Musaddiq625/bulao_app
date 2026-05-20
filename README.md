# Bulao AI: Semi-Autonomous Agentic Service Coordination Platform
### Hackathon Submission Document — Challenge 2: AI Service Orchestrator for the Informal Economy
**Team Member email:** mudasir7t1@gmail.com

---

## 📌 1. Project Overview & Positioning Statement
**Bulao AI** is a **Semi-Autonomous, AI-Powered Service Coordination Platform** optimized for the informal service economy of Pakistan. Instead of building a traditional search-and-filter marketplace app, Bulao AI acts as an autonomous conversational coordinator. It automates the entire service lifecycle—from natural language multi-lingual discovery and map-based geofencing to dynamic price-quoting, scheduling conflict resolution, atomic booking switches, quality loops, and dispute registration.

The system is built entirely on the **Google Antigravity Think-Act-Observe orchestration model**, ensuring that the AI agent has absolute, real-time control over reasoning, execution traces, planning, and dynamic Generative UI (GenUI) adjustments.

---

## 🏗️ 2. System Architecture & Tech Stack

### High-Level Architecture Flow
```text
      [User Multilingual Input] 
                 │
                 ▼
     [Stateless Router Classifier] ──(Out of Scope?)──► [Rejection Widget]
                 │
                 ▼ (Valid)
     [Language Normalizer Agent] ──(Devanagari to Urdu)
                 │
                 ▼
         [Bulao AI Agent] ◄────────────────────────────────────────┐
                 │                                                 │
      [Think-Act-Observe Loop] (Antigravity Trace)                 │
                 │                                                 │
                 ├─► [GenUI Layout Generator]                      │
                 │     (Visual Provider & Receipt Cards)           │
                 │                                                 │
                 └─► [13 Function-Calling Tools]                   │
                       │                                           │
                       ├─► [Firestore DB]                          │
                       ├─► [Map Picker Location Sheet] ────────────┘
                       └─► [Booking Conflict & Reschedule Engine]
```

### Technical Stack
*   **Mobile Client Framework:** Flutter (Dart) compiled natively to APK, with **Provider** state management.
*   **Orchestration & AI Core:** Powered by the **Firebase AI SDK** implementing **Gemini 3.1 Flash-Lite** (primary model for 90% of low-latency interactions) and **Gemini 3.1 Pro** (automatic reasoning fallback during rate limits or overload).
*   **State & Database Layer:** Firebase Firestore (storing active provider indexes, bookings, dispute collections, and switch feedback reports).
*   **GenUI Engine:** Centralized JSON layout parser that dynamically translates LLM visual instructions into native Dart widgets (such as `ProviderCard`, `ReceiptCard`, and selections button wraps).

---

## 🤖 3. Core AI Agents & Antigravity Role
Google Antigravity acts as the central brain and orchestrator of the entire platform. Rather than using fixed-rule APIs, the system delegates active reasoning tasks to specialized agents:

1.  **Fast Stateless Router Agent (`isQueryValid`):** A lightweight classifier running on Gemini 3.1 Flash-Lite. It analyzes user inputs in under 300ms, filtering out-of-scope discussions (politics, scripting, off-topic) before the main session begins.
2.  **Input Normalizer Agent (`normalizeInput`):** Intercepts Devanagari Hindi text and transliterates it contextually into clean Urdu script, ensuring linguistic alignment for subsequent models.
3.  **Active Slot-Filling Agent:** Guides the conversational flow to gather required parameters (service category, day, urgency) step-by-step, blocking guessing or database hallucination.
4.  **Generative UI (GenUI) Layout Planner:** Dynamically designs visual layouts in real-time, deciding exactly when to present interactive selection wraps or render rich receipts.

---

## ⚙️ 4. Challenge 2: Intelligent Match-Making & Dynamic Pricing
Rather than simple sorting or proximity lists, Bulao AI scores and coordinates providers dynamically using six distinct factors:

1.  **Proximity & Travel Geofencing:** Utilizes coordinates generated from the client-side map picker to analyze exact distances (`distance_km`) and travel delays (`estimated_travel_time_mins`).
2.  **Strict Slot Availability Enforcement:** Reconciles the booking weekday with the provider's active calendar data. If no slots overlap, the agent is strictly prohibited from guessing and must prompt the user for alternate dates.
3.  **Provider Trust & Score Indexing:** Computes an aggregated score based on historical ratings, total reviews, `reliabilityScore` (ratio of job completion), and `cancellationRate`.
4.  **Urgency & Surge Pricing:** Urgent requests (High Urgency) automatically trigger a **30% surge surcharge** on top of the provider's base fee.
5.  **Complexity Surcharges:** Evaluates task descriptions and classifies the job as `basic` (base rate), `intermediate` (adds 50% hourly rate), or `complex` (adds 100% hourly rate).
6.  **Loyalty System Discounting:** Cross-references the database for past transactions. Repeat customers automatically receive a **5% loyalty discount** on the invoice total.

---

## 🛠️ 5. The Agentic Toolset (13 Specialized Tools)
The Bulao AI agent communicates with the client, databases, and device features through a robust, registered toolset:

| Tool Name | Realized Action & DB Operations |
| :--- | :--- |
| `find_providers` | Performs geofenced query returning nearby provider cards, reliability scores, and weekly working slots. |
| `calculate_price_quote` | Runs multi-factor pricing formulas (base fee, distance surcharge, complexity, surge, loyalty). |
| `book_service` | Confirms booking and schedules the session, enforcing scheduling buffers. |
| `check_booking_conflicts` | Detects overlapping bookings within 1 hour on the user's active calendar. |
| `switch_booking` | Atomically cancels a conflicting job and registers the new booking in a single database transaction. |
| `cancel_booking` | Safely marks a scheduled booking status to cancelled. |
| `complete_service_and_rate` | Completes active bookings, applies stars, and flags past switching histories. |
| `record_switch_feedback` | Captures and logs customer reasoning (e.g., lower price, better rating) after a provider switch. |
| `request_user_location` | Intercepts conversation to launch the native map sheet (`choose_from_map`) for precise user geocoding. |
| `get_recent_bookings` | Retrieves last 5 user bookings contextually, preventing the AI from ever asking for a Booking ID. |
| `get_current_time` | Fetches local system time (PK Offset) to easily resolve terms like "tomorrow at 5 PM". |
| `trigger_confetti` | Triggers high-fidelity visual particle animations on the client screen upon scheduling success. |

---

## 📊 6. Provider Dataset Schema
Each provider document in Firestore has a comprehensive schema to enable intelligent AI matching:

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

---

## 🛡️ 7. Robustness Evidence & Edge Cases
Bulao AI was engineered specifically to handle real-world operational errors and recover seamlessly without crashing or confusing the user:

1.  **Low-Confidence / Misspelled Input Fallback:** When a query is highly ambiguous, the agent asks single clarifying questions and regenerates contextual selection buttons instead of proceeding blindly.
2.  **Scheduling Overlaps & Traveling Buffers:** When a booking is submitted, the matching logic enforces a **90-minute safety buffer** (60 min job time + 30 min travel gap). If a collision occurs, it rejects the booking and suggests two conflict-free slots.
3.  **Atomic Switch Recovery & Lock-in Window:** Enforces a **120-minute cancellation lock-in**. If a conflict is discovered:
    - *If conflict starts in >= 120 minutes:* Explains the overlap and allows the user to click a GenUI button to atomically swap providers (canceling the old and booking the new).
    - *If conflict starts in < 120 minutes:* Politely blocks cancellation and suggests double-booking with `ignoreConflicts: true` or picking a clean slot.
4.  **Automatic Stable API Failover:** If the primary preview model gets rate-limited, the `AiService` catches the 429/503 error, preserves active chat history turns, and seamlessly fails over to a stable, highly optimized `gemini-2.5-flash` model.
5.  **Language Conversions:** Detects Hindi script inputs and translates them to Urdu script inside the `normalizeInput` agent.

---

## 📈 8. Cost, Latency, & 10x/100x Scalability Discussion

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

## ⚖️ 9. Baseline Comparison: Non-Agentic vs Bulao AI

| Operational Feature | Traditional Database Systems | Bulao AI (Agentic System) |
| :--- | :--- | :--- |
| **Provider Discovery** | Static listing sorted strictly by distance. | Multilingual conversational ranking evaluating ratings, cancel rates, and reliability. |
| **Pricing Calculation** | Flat price sheets that fail to match complexity. | Complexity, surge, distance, and loyalty calculations bundled inside a clean `ReceiptCard`. |
| **Calendar Clashes** | Overlap check fails or lets manual double-bookings occur. | Proactive conflict verification with 90-minute buffers and alternate slot suggestions. |
| **Cancellation Disputes** | Hard rejections or complex refund forms. | Conversational, atomic provider-switching with post-cancel feedback loops. |
| **AI Transparency** | Hidden background API calls (Black box). | Real-time `AgentActivityController` trace rendering reasoning steps visually in the chat. |

---

## ⏳ 10. Assumptions & Safety/Privacy Note
- **Timezone Awareness:** The agent executes relative time calculations (e.g., "tomorrow morning") by calling the system timezone metadata context (`get_current_time`), translating it relative to UTC+5 (PKT).
- **Safety Filtering:** The core model includes strict safety filters against Harassment, Hate Speech, and Dangerous Content.
- **Data Privacy:** Spatial coordinates and user addresses are transiently scoped inside active chat contexts and only written securely to authorized booking collections on Firestore—never shared with external LLM third parties.

---

## 🚀 11. Setup & Installation Instructions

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