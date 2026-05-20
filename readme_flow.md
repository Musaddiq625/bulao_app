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
    USER ||--o{ BOOKING : makes
    USER {
        string uid PK
        string name
        string phone
        double latitude
        double longitude
    }
    
    SERVICE_PROVIDER ||--o{ BOOKING : accepts
    SERVICE_PROVIDER {
        string uid PK
        string name
        double rating
        double basePrice
        list categories
        list availability
        double reliabilityScore
    }
    
    BOOKING ||--o{ DISPUTE : generates
    BOOKING {
        string bookingId PK
        string userId FK
        string providerId FK
        datetime scheduledAt
        string status
        double totalPrice
    }
    
    DISPUTE {
        string disputeId PK
        string bookingId FK
        string userId FK
        string type
        string status
        string description
    }
    
    BOOKING ||--o{ FEEDBACK : triggers
    FEEDBACK {
        string userId FK
        string reason
        string explanation
    }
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
