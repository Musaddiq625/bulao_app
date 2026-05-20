# Bulao AI: App Flow & Orchestration Architecture

This document visualizes the internal logic of the Bulao App, detailing how the AI Agent, Backend Tools, and User Interface interact within the **Antigravity Workflow**.

---

## 1. High-Level App Flow
The following diagram illustrates the complete lifecycle of a user request, from input to service completion.

```mermaid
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
```

---

## 2. AI Tool Orchestration (Sequence Diagram)
This diagram shows the "Think-Act-Observe" loop where the AI decides to call specific tools based on the conversation context.

```mermaid
sequenceDiagram
    participant U as User
    participant AI as Bulao AI Agent
    participant T as Function Calling Tools
    participant DB as Firestore / Repo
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
    T->>DB: Query nearby plumbers
    DB-->>T: Provider List (Ali, Ahmed, etc.)
    T-->>AI: List with performance scores
    AI->>T: check_booking_conflicts(time)
    T-->>AI: No conflicts found
    end

    AI->>UI: Render ProviderCard + ReceiptCard
    U->>UI: Taps "Book Now"
    AI->>T: book_service(...)
    T->>DB: Create Booking Document
    T->>UI: trigger_confetti()
    AI->>U: "Booking Confirmed! 🎊"
```

---

## 3. Data Architecture (ERD)
The relationship between core entities in the Bulao ecosystem.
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
---

## 4. Tool Registry Overview

| Category | Tools | Description |
| :--- | :--- | :--- |
| **Discovery** | `find_providers`, `request_user_location` | Geofenced search and spatial context gathering. |
| **Logic** | `check_booking_conflicts`, `calculate_price_quote` | Decision support and dynamic pricing. |
| **Execution** | `book_service`, `cancel_booking`, `switch_booking` | Atomic state changes in the booking lifecycle. |
| **Utility** | `get_current_time`, `trigger_confetti`, `get_recent_bookings` | Context resolution and UI feedback. |
| **Post-Service** | `complete_service_and_rate`, `record_switch_feedback`, `raise_dispute` | Satisfaction tracking and dispute management. |

---

## 5. Antigravity State Machine
The AI transitions through these states during a session:

1.  **IDLE**: Waiting for user input.
2.  **NORMALIZING**: Converting script/language.
3.  **VALIDATING**: Semantic guardrail check.
4.  **SLOT_FILLING**: Gathering mandatory booking details.
5.  **DISCOVERING**: Searching for providers and locations.
6.  **ORCHESTRATING**: Running conflicts, quotes, and rankings.
7.  **EXECUTING**: Finalizing the booking.
8.  **CELEBRATING**: Success UI feedback.

---
