# Implementation Plan - Time Conflict Bookings and Flexible Switching

Introduce intelligent schedule conflict detection, flexible provider switching, and customized cancellation notifications for the Bulao App AI coordination platform.

## User Review Required

> [!IMPORTANT]
> **Cancellation Lock-In Window (Customizable Global Variable)**
> - We will introduce a global configuration variable: `cancellationWindowMinutes` (default: `120` minutes, i.e., 2 hours). This makes the lock-in window fully configurable.
> - This variable will be used dynamically throughout the codebase for validation checks and user notifications.
> - At the time of booking, the system will explicitly inform the user: *"You can cancel or update your booking up to X minutes before the scheduled time."* where X is dynamically pulled from `cancellationWindowMinutes`.

> [!NOTE]
> **Conflict Window and Multi-Provider Support**
> - A conflict is defined as any existing active booking (status `confirmed` or `disputed`) that falls within **60 minutes (1 hour)** of the proposed new booking time.
> - **Multi-Provider Bypass**: If a conflict is detected, the agent will **warn** the user but will **not** block them. The user will be given the option to:
>   1. **Switch**: Cancel the old conflicting booking and book the new provider.
>   2. **Keep Both**: Proceed with the new booking anyway, keeping both providers/services active for the same time.
> - To support this, we will add an `ignoreConflicts` flag (boolean) to the `book_service` tool. If `ignoreConflicts` is true, the tool will bypass the conflict check and create the booking.

---

## Proposed Changes

We will modify two core files in the services layer of the application:
1. `lib/view_model/services/function_calling_tools.dart` - Register the new tools, add global configurations, implement checks, and support `ignoreConflicts`.
2. `lib/view_model/services/ai_service.dart` - Update the system instructions to orchestrate conflict notifications, switching options, and multi-provider options.

### View Model / Services

#### [MODIFY] [function_calling_tools.dart](file:///Users/musaddiq/Documents/GitHub/bulao_app/lib/view_model/services/function_calling_tools.dart)

- **Configuration Variable**:
  - `static int cancellationWindowMinutes = 120;`

- **Updated Tool Declarations**:
  - `book_service`: Add `ignoreConflicts` (Schema.boolean) parameter.
  - `check_booking_conflicts`:
    - Parameters: `scheduledTime` (String, ISO8601).
    - Returns: list of conflicts, including `canCancel` and `lockInMinutes` (based on `cancellationWindowMinutes`).
  - `switch_booking`:
    - Parameters: `oldBookingId`, `providerId`, `serviceName`, `scheduledTime`, `address`.

- **Updated Executor Actions in `executeFunction`**:
  - `book_service`: If `ignoreConflicts` is false, first check for conflicts using the same logic as `check_booking_conflicts`. If conflicts exist, return a conflict warning without creating the booking, so the agent can prompt the user. If `ignoreConflicts` is true, or if no conflicts exist, proceed with booking creation and return a success message that dynamically says: *"Booking confirmed! You can cancel or update your booking up to X minutes before the scheduled time."* (dynamically resolved using `cancellationWindowMinutes`).
  - `check_booking_conflicts`: Implement conflict scanning, checking the time difference against `cancellationWindowMinutes`.
  - `switch_booking`: Verify the cancellation window of the old booking using `cancellationWindowMinutes` and create the new booking.

#### [MODIFY] [ai_service.dart](file:///Users/musaddiq/Documents/GitHub/bulao_app/lib/view_model/services/ai_service.dart)

- **System Instruction Update**:
  - Direct the agent to warn the user conversationally if a conflict is detected when trying to book.
  - Ask the user if they want to:
    1. **Switch**: Cancel the previous booking and book the new one.
    2. **Keep both**: Book both services at the same time.
  - If the old booking is not cancelable because it starts in less than `cancellationWindowMinutes` minutes, the agent should say: *"You can't cancel your existing booking since it starts in less than X minutes, but if you'd like, I can still book this new service so you have both, or we can choose another time."*
  - If the user wants to switch, call `switch_booking`.
  - If the user wants to keep both, call `book_service` with `ignoreConflicts: true`.

---

## Verification Plan

### Automated/Unit Verification
- Create a scratch verification script in `<appDataDir>/brain/<conversation-id>/scratch/test_conflict.dart`.
- Run the script to verify that:
  - `book_service` properly stops on conflict when `ignoreConflicts` is false, and succeeds when `ignoreConflicts` is true.
  - `switch_booking` obeys the `cancellationWindowMinutes` limit dynamically.
  - The dynamic confirmation message contains the correct number of minutes.

### Manual Verification
- Verify the conversation flow in the chat screen. Ensure the warning displays properly and presents both "Switch" and "Keep Both" options.
