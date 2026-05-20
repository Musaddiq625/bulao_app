# Bulao AI Project: Challenge 2 — Intelligent Provider Selection

This document provides a technical overview of the **Bulao AI Agent**, focusing on the **Intelligent Provider Selection** (Challenge 2) and the underlying **Antigravity Workflow** that powers the agentic orchestration.

---

## 1. System Architecture

The Bulao platform is built as a **Semi-Autonomous AI-Powered Service Coordination Platform**. It uses a centralized intelligence layer to manage the lifecycle of a service request, moving beyond simple filtering to active reasoning.

### Core Components:
- **Bulao Agent (Intelligence Layer)**: Powered by Gemini 3.1 Flash / 3.1 Pro via `FirebaseAI`. It uses structured system instructions to manage slot-filling, conflict resolution, and decision-making.
- **Antigravity Workflow (Orchestration)**: The "Think-Act-Observe" loop implemented via recursive function calling and a visible **Agent Activity Trace**.
- **GenUI (Interactive UI)**: A dynamic rendering system (using `SurfaceController`) that allows the AI to generate interactive buttons, `ProviderCard`, and `ReceiptCard` via JSON blocks.
- **Function Calling Tools**: A registry of 13+ specialized tools that bridge the LLM to Firestore, Location services, and Booking logic.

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
