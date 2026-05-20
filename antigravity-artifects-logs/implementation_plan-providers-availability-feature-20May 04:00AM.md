# Provider Availability Feature – User Side Only Implementation Plan

## Goal Description
Add a user‑focused flow that fetches a service provider’s availability (enabled days and time slots) and presents only the valid slots to the user after they select a date. No modifications are made to any provider‑dashboard screens.

---

## User Review Required
> [!IMPORTANT] 
> Confirm that all changes are confined to user‑side UI (booking flow, active service view, etc.) and that provider‑dashboard files are left untouched.

---

## Open Questions (Answered)
1. **Where to display availability?** – Only after the user selects a date in the booking flow; days are shown only on request.
2. **Localization of weekday names?** – Use the app’s current locale; generate weekday strings via `DateFormat.EEEE` based on locale.
3. **Offline caching?** – No caching; show a placeholder UI when offline.

---

## Proposed Changes
### 1. Model Enhancements (`lib/models/service_provider_model.dart`)
- Add helper `bool isDayEnabled(int dayIndex)` that checks the `availability` list for the given weekday index and returns `false` if the day entry is missing or marked disabled.
- Add method `List<TimeRange> getTimeSlotsForDay(int dayIndex)` that returns a list of `TimeRange` objects (`from`, `to`) for the enabled day.
- Create `TimeRange` data class with `TimeOfDay start` and `TimeOfDay end` and a `bool contains(TimeOfDay)` helper.

### 2. Repository (`lib/repo/service_provider_repo.dart`)
- Add `Future<ServiceProvider?> fetchProviderById(String id)` (if not existing) that retrieves provider data including `availability`.
- Add a method `Future<List<TimeRange>> getAvailableSlots(String providerId, int dayIndex)` which uses the model helpers above.
- Ensure proper error handling for network failures.

### 3. Controller (`lib/view_model/controllers/booking_controller.dart`)
- Introduce `BookingController` (or extend existing) with state:
  - `DateTime? selectedDate`
  - `int? selectedDayIndex`
  - `List<TimeRange> availableSlots = []`
- Method `selectDate(DateTime date)` computes `dayIndex = date.weekday % 7` (Monday=0) and calls repo to fetch slots; updates `availableSlots`.
- Method `selectSlot(TimeRange slot)` stores chosen slot.
- Expose streams/notifiers for UI to react.

### 4. UI Widgets
#### a. Date Picker Integration
- In the user booking screen (e.g., `provider_active_service_view.dart`), replace the generic “Select Time” button with a two‑step flow:
  1. Show a calendar picker (use `showDatePicker`).
  2. After date selection, invoke `controller.selectDate`.
- If the selected day is disabled, show a friendly message using localized text (e.g., "Provider not available on this day").

#### b. Time Slot List (`AvailabilitySlotList` widget)
- New widget that takes `List<TimeRange>` and displays each slot as a premium glass‑morphism card with hover/tap animations.
- Slots are disabled visually if they fall outside provider’s `from`‑`to` range (should not happen after filtering).
- Selecting a slot calls `controller.selectSlot`.
- If `availableSlots` is empty, show a placeholder illustration (generated via `generate_image` if needed) with a message like "No slots available for the selected day."

#### c. Localization
- Use `AppLocalizations.of(context).weekdayName(dayIndex)` or `DateFormat('EEEE', locale).format(date)` to display day names matching the app language.
- No hard‑coded English strings for weekdays.

### 5. Error & Edge‑Case Handling
- **Network error / offline**: Detect via `Connectivity` package; show placeholder UI with retry button.
- **Empty or malformed availability**: Guard in model helpers; treat as no availability and inform the user.
- **Duplicate slots**: Ensure `TimeRange` equality check prevents duplicates when merging data.
- **Time‑zone differences**: Use UTC timestamps from backend; convert to device local time before displaying.

### 6. Tests
- **Unit tests** for model helpers (`isDayEnabled`, `getTimeSlotsForDay`).
- **Repository tests** mocking HTTP response to verify slot extraction.
- **Controller tests** for date selection flow and slot list updates.
- **Widget tests** for `AvailabilitySlotList` ensuring only enabled slots are rendered and localized day names appear correctly.

---

## Verification Plan
### Automated Tests
- Run `flutter test ./test/model/service_provider_model_test.dart`
- Run `flutter test ./test/repo/service_provider_repo_test.dart`
- Run `flutter test ./test/view_model/booking_controller_test.dart`
- Run `flutter test ./test/widgets/availability_slot_list_test.dart`

### Manual Verification
1. Launch the app on a device.
2. Navigate to a provider’s booking flow.
3. Pick a date that is enabled – verify the correct time slots appear.
4. Pick a disabled day – verify the appropriate message.
5. Switch app language (e.g., English ↔ Urdu) – confirm weekday names update.
6. Turn off network – ensure placeholder UI shows with retry option.

---

## Documentation Updates
- Add documentation comments to new model methods.
- Update README section “Booking Flow” with a diagram of the new two‑step availability selection.
- Add localization guide entry for weekday handling.

---

*This plan is stored as an artifact and awaits your approval before any code changes are made.*
