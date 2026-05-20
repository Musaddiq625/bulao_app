# Bulao AI Project: Challenge 2 — Intelligent Provider Selection

This document provides a technical overview of the **Bulao AI Agent**, focusing on the **Intelligent Provider Selection** (Challenge 2) and the underlying **Antigravity Workflow** that powers the agentic orchestration.

---

## High-Level App Flow
The following diagram illustrates the complete lifecycle of a user request, from input to service completion.

graph TD
    A[User Input: Urdu/Roman Urdu/English] --> B{Normalization Agent}
    B -->|Hindi Script Detected| C[Convert to Urdu Script]
    B -->|Standard Input| D[Semantic Guardrail]
    C --> D
    
    D -->|Out of Scope| E[Polite Rejection]
    D -->|Valid Query| F[Understanding Agent]
    
    F --> G{Slot Filling Loop}
    G -->|Missing Details| H[Ask Service/Day/Urgency]
    H --> G
    
    G -->|Details Complete| I[Request User Location]
    I --> J[Map Picker / GPS]
    
    J --> K[Recursive Tool Execution]
    K --> L[Find Providers]
    L --> M[Conflict Check]
    M --> N[Price Quote Calculation]
    N --> O[User Confirmation via GenUI]
    
    O --> P[Booking Execution]
    P --> Q[Trigger Confetti]
    Q --> R[Success Message]

## AI Agent Lifecycle
The AI follows a recursive orchestration cycle:

flowchart LR

    INPUT[User Input]
    NORMALIZE[Normalize Input]
    VALIDATE[Semantic Validation]
    THINK[Reasoning]
    TOOLCALL[Execute Tool]
    OBSERVE[Observe Result]
    RESPOND[Generate Response]
    GENUI[Render Interactive UI]

    INPUT --> NORMALIZE
    NORMALIZE --> VALIDATE
    VALIDATE --> THINK
    THINK --> TOOLCALL
    TOOLCALL --> OBSERVE
    OBSERVE --> THINK
    THINK --> RESPOND
    RESPOND --> GENUI

## AI Tool Orchestration (Sequence Diagram)
This diagram shows the “Think-Act-Observe” loop where the AI decides to call specific tools based on the conversation context.

sequenceDiagram
    participant U as User
    participant AI as Bulao AI Agent
    participant T as Function Calling Tools
    participant DB as Firestore
    participant UI as Flutter GenUI

    U->>AI: "I need a plumber for tomorrow"
    AI->>T: get_current_time()
    T-->>AI: 2026-05-20
    AI->>U: "Sure! What is the urgency?"
    U->>AI: "High urgency"
    AI->>UI: request_user_location(choose_from_map)
    U->>UI: Selects DHA Phase 5
    UI-->>AI: coordinates(lat, lon)
    
    rect rgb(240, 240, 240)
    Note over AI, DB: Recursive Execution Phase
    AI->>T: find_providers(category: plumber, ...)
    T->>DB: Query service_providers collection
    DB-->>T: Provider List (Ali, Ahmed, etc.)
    T-->>AI: List with performance scores
    AI->>T: check_booking_conflicts(time)
    T->>DB: Query bookings collection
    T-->>AI: No conflicts found
    end

    AI->>UI: Render ProviderCard + ReceiptCard
    U->>UI: Taps "Book Now"
    AI->>T: book_service(...)
    T->>DB: Create doc in bookings + log to user_performance_history
    T->>UI: trigger_confetti()
    AI->>U: "Booking Confirmed! 🎊"

## Tool Execution Pipeline
Every tool follows:

flowchart LR

    AGENT[AI Agent]
    TOOL[Tool Executor]
    LOGIC[Business Logic]
    DB[(Firestore)]
    RESULT[Structured Result]

    AGENT --> TOOL
    TOOL --> LOGIC
    LOGIC --> DB
    DB --> LOGIC
    LOGIC --> RESULT
    RESULT --> AGENT

## AI + Tool Architecture
graph TD

    GEMINI[Gemini 3.1 Flash / Pro]

    SYSTEM[System Instructions]

    MEMORY[Conversation Memory]

    TOOLS[Tool Registry]

    GENUI[GenUI Renderer]

    GEMINI --> SYSTEM
    GEMINI --> MEMORY
    GEMINI --> TOOLS
    GEMINI --> GENUI

## End-to-End Request Lifecycle
flowchart LR

    USER[User Request]

    AI[AI Understanding]

    TOOL[Tool Execution]

    DB[(Firestore)]

    UI[GenUI Rendering]

    BOOKING[Booking Confirmation]

    USER --> AI
    AI --> TOOL
    TOOL --> DB
    DB --> TOOL
    TOOL --> AI
    AI --> UI
    UI --> BOOKING

## 1. System Architecture

The Bulao platform is built as a **Semi-Autonomous AI-Powered Service Coordination Platform**. It uses a centralized intelligence layer to manage the lifecycle of a service request, moving beyond simple filtering to active reasoning.

### Core Components:
- **Bulao Agent (Intelligence Layer)**: Powered by Gemini 3.1 Flash / 3.1 Pro via `FirebaseAI`. It uses structured system instructions to manage slot-filling, conflict resolution, and decision-making.
- **Antigravity Workflow (Orchestration)**: The "Think-Act-Observe" loop implemented via recursive function calling and a visible **Agent Activity Trace**.
- **GenUI (Interactive UI)**: A dynamic rendering system (using `SurfaceController`) that allows the AI to generate interactive buttons, `ProviderCard`, and `ReceiptCard` via JSON blocks.
- **Function Calling Tools**: A registry of 13+ specialized tools that bridge the LLM to Firestore, Location services, and Booking logic.

---

## Firestore Database Schema

The platform uses **6 root-level Firestore collections**. All data access is performed through dedicated repository classes (`*_repo.dart`).

### Collections Overview

| # | Collection | Repo | Purpose |
|:--|:-----------|:-----|:--------|
| 1 | `api` | `GroqRepository` | Stores third-party API keys (e.g., Groq Whisper key). |
| 2 | `bookings` | `BookingRepo` | All booking records linking users to providers. |
| 3 | `disputes` | `DisputeRepo` | Dispute tickets raised against bookings. |
| 4 | `service_providers` | `ServiceProviderRepo` | Provider profiles, ratings, availability, and pricing. |
| 5 | `user_performance_history` | `BookingRepo` | Audit log of user booking activity (create, cancel, complete). |
| 6 | `users` | `UserRepo` | User profiles with location and rating. |

### Entity-Relationship Diagram

```mermaid
erDiagram
    users {
        string uid PK
        string name
        string email
        string phone
        string profile_image
        double latitude
        double longitude
        double user_rating
    }

    service_providers {
        string uid PK
        string user_id FK
        string name
        string business_name
        string phone
        string email
        string profile_image
        string description
        list categories
        list services
        double rating
        int total_reviews
        double reliability_score
        double on_time_score
        double cancellation_rate
        double base_price
        double hourly_rate
        boolean emergency_available
        double latitude
        double longitude
        list skills
        list availability
    }

    bookings {
        string booking_id PK
        string user_id FK
        string provider_id FK
        string service_name
        string description
        timestamp scheduled_at
        string address
        double latitude
        double longitude
        double total_price
        string status
        boolean has_dispute
        boolean support_transferred
        timestamp created_at
        timestamp completed_at
    }

    disputes {
        string uid PK
        string booking_id FK
        string user_id FK
        string provider_id FK
        string raised_by
        string type
        string title
        string description
        string status
        boolean support_transferred
        string support_agent_id
        double risk_score
        string resolution
        timestamp created_at
        timestamp resolved_at
    }

    user_performance_history {
        string doc_id PK
        string user_id FK
        string booking_id FK
        string action
        timestamp timestamp
        map details
    }

    api {
        string doc_id PK
        string apiKey
    }

    users ||--o{ bookings : "places"
    service_providers ||--o{ bookings : "fulfills"
    bookings ||--o| disputes : "may trigger"
    users ||--o{ disputes : "raises"
    users ||--o{ user_performance_history : "generates"
    bookings ||--o{ user_performance_history : "logs"
```

### Tool → Collection Data Flow

```mermaid
flowchart LR
    find_providers[find_providers] --> SP[(service_providers)]
    book_service[book_service] --> B[(bookings)]
    book_service --> UPH[(user_performance_history)]
    check_conflicts[check_booking_conflicts] --> B
    switch_booking[switch_booking] --> B
    switch_booking --> UPH
    record_feedback[record_switch_feedback] --> B

    subgraph Auth & Config
        groq_transcribe[Groq Transcription] --> API[(api)]
    end

    subgraph User Management
        user_repo[UserRepo] --> U[(users)]
    end

    subgraph Dispute System
        dispute_repo[DisputeRepo] --> D[(disputes)]
        dispute_repo --> B
    end
```

---

## 2. Provider Dataset Schema

The `find_providers` tool returns a rich dataset for each provider, enabling the agent to make informed decisions.

| Field | Type | Description |
| :--- | :--- | :--- |
| `id` | String | Unique provider identifier. |
| `name` | String | Provider's full name. |
| `rating` | Double | Aggregate user rating (1.0 - 5.0). |
| `reliabilityScore` | Double | AI-calculated score based on job completion (0-100). |
| `onTimeScore` | Double | Historical punctuality record (0-100). |
| `totalReviews` | Integer | Total count of user reviews. |
| `cancellationRate` | Double | Percentage of jobs cancelled by the provider. |
| `basePrice` | Double | Standard call-out fee (PKR). |
| `availability` | List<Map> | Weekly schedule (e.g., `[{"day": "Monday", "from": "09:00", "to": "17:00"}]`). |
| `distance_km` | Double | Geofenced distance from user location. |
| `estimated_travel_time_mins` | Integer | Calculated travel time based on distance. |

---

## 3. Intelligent Matching Factors (Challenge 2)

The agent dynamically ranks and selects providers based on weighted factors defined in the logic and tools:

1.  **Proximity**: Uses `distance_km` and `estimated_travel_time_mins` from `find_providers`.
2.  **Availability Enforcement**: Strictly matches provider slots. If no slot matches, the agent is forbidden from guessing and must ask for a new date.
3.  **Trust & Performance**: Prioritizes providers with higher `reliabilityScore`, `onTimeScore`, and lower `cancellationRate`.
4.  **Urgency Adaptation**: For "High" urgency requests, the `calculate_price_quote` tool applies a `surgePricing` (30% of base fee).
5.  **Complexity Matching**: Pricing adapts to `basic`, `intermediate`, or `complex` job types.
6.  **Loyalty Integration**: Users with past bookings receive a 5% `loyaltyDiscount` automatically.

---

## 4. Antigravity Workflow

The workflow trace (visible via `AgentActivityController`) demonstrates the agent's reasoning process:

1.  **Normalization**: `normalizeInput` converts Hindi script or mixed Roman Urdu to a unified context.
2.  **Semantic Routing**: `isQueryValid` filters out-of-scope topics (politics, etc.) before reaching the main agent.
3.  **Intelligent Slot Filling**: Interactively gathers `service`, `day`, and `urgency` one-at-a-time using GenUI buttons.
4.  **Spatial Discovery**: Invokes `request_user_location` (map picker) to get precise coordinates.
5.  **Recursive Orchestration**:
    - Queries providers via `find_providers`.
    - Performs **Conflict Checking** (`check_booking_conflicts`) to prevent double-booking.
    - Offers **Switching Logic** (`switch_booking`) if a conflict is detected.
6.  **Celebration**: Triggers `confetti` tool upon successful `book_service` execution.

---

## 5. APIs & Toolset

| Tool | Purpose |
| :--- | :--- |
| `find_providers` | Geofenced search with performance metrics. |
| `calculate_price_quote` | Multi-factor dynamic pricing breakdown. |
| `book_service` | Confirms booking with 90-min buffer intelligence. |
| `check_booking_conflicts` | Detects overlapping bookings within 1 hour. |
| `switch_booking` | Atomically cancels old and books new service. |
| `request_user_location` | Map-based location selection. |
| `trigger_confetti` | UI-side celebration of successful workflows. |
| `record_switch_feedback` | Captures "Why did you switch?" feedback. |

---

## 6. Assumptions & Context

- **Geographic Focus**: Optimized for Pakistan (PKR currency, UTC+5).
- **Time Management**: Assumes a 90-minute buffer (60m job + 30m travel) between bookings for the same provider.
- **Cancellation Rights**: Users can cancel/switch up to 120 minutes before the scheduled time.
- **Data Integrity**: Assumes provider availability and rates are synced in Firestore.

---

## 7. Cost & Latency Analysis

- **Latency**: 
    - Validation: ~300ms (Flash Lite).
    - Main Response: ~2s (Streaming allows immediate feedback).
- **Cost Efficiency**:
    - Primary usage of **Gemini 3.1 Flash-Lite** for 90% of tasks.
    - **Gemini 3.1 Pro** reserved for complex reasoning fallbacks.
- **Optimization**: Stateless routing and small-context validation minimize token overhead.

---

## 8. Baseline Comparison

| Feature | Traditional Marketplace | Bulao AI (Agentic) |
| :--- | :--- | :--- |
| **Discovery** | Manual scrolling and filtering. | Agentic ranking based on 6+ performance metrics. |
| **Conflict Resolution** | User must manually manage overlaps. | Agent detects conflicts and offers "Switch" options. |
| **Pricing** | Often hidden or fixed. | Dynamic receipt with complexity and loyalty factors. |
| **Interaction** | Form-based inputs. | Multilingual conversational slot-filling. |

---

## 9. Privacy Note & Limitations

- **Privacy**: Location data and PII are only passed to the AI during the active booking session.
- **Limitations**:
    - **Hallucination Risk**: Mitigated by strict tool constraints and slot-filling rules.
    - **Rate Limits**: Subject to Google AI / Firebase AI quotas.
    - **Connectivity**: Real-time tool execution requires active internet.

---
