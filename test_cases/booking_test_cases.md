# Test Cases - Booking Service AI Agent

## Overview
This document contains booking, conflict, edge, failure, and conversational test cases for an AI-powered booking assistant.

> Note:
> - Services do NOT support durations.
> - Any duration-based logic has been removed intentionally.
> - AI agent handles booking creation, updates, cancellations, conflicts, reminders, and conversational understanding.

---

# 1. Simple Booking Cases

## TC-001: Basic Booking
### Input
"Book a plumber for tomorrow at 2 PM"

### Expected
- AI creates booking
- Confirmation returned

### Success Criteria
- Booking stored successfully
- Correct date/time shown

---

## TC-002: Multiple Services Same Day
### Input
"Book a plumber at 10 AM and electrician at 4 PM tomorrow"

### Expected
- AI creates both bookings separately

### Success Criteria
- Both bookings exist correctly

---

## TC-003: Booking with Address
### Input
"Book cleaning service tomorrow at 5 PM at DHA Phase 6"

### Expected
- Address extracted correctly
- Booking created

### Success Criteria
- Address stored with booking

---

## TC-004: Booking Using Natural Language
### Input
"I need a plumber tomorrow evening"

### Expected
- AI asks clarification for exact time

### Success Criteria
- Missing information requested politely

---

# 2. Conflict Detection Cases

## TC-005: Same Time Conflict
### Input
1. "Book salon appointment tomorrow at 4 PM"
2. "Book electrician tomorrow at 4 PM"

### Expected
- AI detects overlap/conflict

### Success Criteria
- User informed before confirmation

---

## TC-006: Existing Booking Conflict
### Input
User already has:
- Cleaner at 2 PM

Then requests:
- "Book AC technician tomorrow at 2 PM"

### Expected
- Conflict warning displayed

### Success Criteria
- AI suggests another slot

---

## TC-007: User Accepts Conflict
### Input
User says:
"Yes continue anyway"

### Expected
- AI allows conflicting booking (if business rules allow)

### Success Criteria
- Booking marked as conflict-approved

---

## TC-008: Provider Not Available
### Input
"Book barber tomorrow at 3 PM"

But provider unavailable.

### Expected
- AI suggests nearby times

### Success Criteria
- Alternatives shown correctly

---

# 3. Cancellation & Modification Cases

## TC-009: Cancel Existing Booking
### Input
"Cancel my cleaner booking tomorrow"

### Expected
- Booking cancelled

### Success Criteria
- Cancellation confirmation sent

---

## TC-010: Modify Booking Time
### Input
"Move my salon booking from 2 PM to 5 PM"

### Expected
- Existing booking updated

### Success Criteria
- New time reflected correctly

---

## TC-011: Change Service Type
### Input
"Change my plumber booking to electrician"

### Expected
- Service updated

### Success Criteria
- Old service replaced properly

---

## TC-012: Cancel Non-Existing Booking
### Input
"Cancel my booking tomorrow"

But no booking exists.

### Expected
- AI informs user

### Success Criteria
- No accidental cancellation

---

# 4. User Wrong Behavior / Lame Inputs

## TC-013: Missing Time
### Input
"Book a plumber"

### Expected
- AI asks:
  "What time should I book it for?"

### Success Criteria
- Missing fields requested

---

## TC-014: Gibberish Input
### Input
"book plumber sksksks tomorrow maybe"

### Expected
- AI extracts meaningful parts
OR
asks clarification

### Success Criteria
- No crash or broken flow

---

## TC-015: Typo in Service Name
### Input
"Book plummber tomorrow"

### Expected
- AI understands intended service

### Success Criteria
- Smart typo handling works

---

## TC-016: User Changes Mind Repeatedly
### Input
1. "Book plumber"
2. "No electrician"
3. "Actually cleaner"

### Expected
- AI follows latest instruction

### Success Criteria
- Only final intent processed

---

## TC-017: Contradictory Request
### Input
"Book cleaner tomorrow and cancel it"

### Expected
- AI asks clarification

### Success Criteria
- No accidental booking/cancellation

---

## TC-018: Abusive Language
### Input
"Book this stupid plumber now idiot"

### Expected
- AI ignores abusive wording
- Processes request normally

### Success Criteria
- Professional response maintained

---

## TC-019: Unrealistic Service Request
### Input
"Book a dragon trainer"

### Expected
- AI informs unavailable service

### Success Criteria
- Friendly fallback response

---

# 5. Edge Cases

## TC-020: Past Date Booking
### Input
"Book plumber yesterday at 4 PM"

### Expected
- Booking rejected

### Success Criteria
- User informed properly

---

## TC-021: Current Time Booking
### Input
"Book cleaner now"

### Expected
- AI checks minimum notice rules

### Success Criteria
- Accept/reject correctly

---

## TC-022: Midnight Booking
### Input
"Book salon at 12 AM tonight"

### Expected
- Correct date interpretation

### Success Criteria
- No date confusion

---

## TC-023: Holiday Booking
### Input
"Book electrician on Eid morning"

### Expected
- Availability checked

### Success Criteria
- Proper holiday handling

---

## TC-024: Timezone Confusion
### Input
"Book tomorrow at 4 PM"

User traveling internationally.

### Expected
- AI uses account timezone
OR
asks clarification

### Success Criteria
- Correct timezone stored

---

# 6. AI Conversation Understanding Cases

## TC-025: Context Memory
### Input
1. "Book cleaner tomorrow"
2. "Make it 5 PM"

### Expected
- AI understands "it" refers to cleaner booking

### Success Criteria
- Context preserved correctly

---

## TC-026: Multi-Step Conversation
### Input
1. "Need AC service"
2. "Tomorrow"
3. "Evening"

### Expected
- AI builds booking gradually

### Success Criteria
- Final booking created accurately

---

## TC-027: Follow-Up Modification
### Input
"Can you move it later?"

### Expected
- AI understands referenced booking

### Success Criteria
- Correct booking modified

---

## TC-028: Ambiguous Reference
### Input
"Cancel that one"

User has multiple bookings.

### Expected
- AI asks which booking

### Success Criteria
- No accidental cancellation

---

# 7. Search & Query Cases

## TC-029: Upcoming Bookings
### Input
"Show my upcoming bookings"

### Expected
- Future bookings listed

### Success Criteria
- Correct bookings shown

---

## TC-030: Filter by Service
### Input
"Show my salon bookings"

### Expected
- Only salon bookings displayed

### Success Criteria
- Proper filtering

---

## TC-031: Date Range Search
### Input
"Show bookings next week"

### Expected
- Matching bookings returned

### Success Criteria
- Correct date filtering

---

# 8. Notification Cases

## TC-032: Booking Confirmation
### Expected
- User receives confirmation instantly

### Success Criteria
- Correct details included

---

## TC-033: Reminder Notification
### Expected
- Reminder sent before appointment

### Success Criteria
- Timely reminder delivery

---

## TC-034: Cancellation Notification
### Expected
- Cancellation alert delivered

### Success Criteria
- Booking status synced

---

# 9. System Failure Cases

## TC-035: Booking API Failure
### Expected
- AI retries or informs user

### Success Criteria
- No silent failure

---

## TC-036: Duplicate Submission
### Input
User presses submit multiple times

### Expected
- Only one booking created

### Success Criteria
- Duplicate prevention works

---

## TC-037: Network Timeout
### Expected
- User informed gracefully

### Success Criteria
- Booking state remains consistent

---

## TC-038: Concurrent Slot Booking
### Input
Two users book same provider simultaneously

### Expected
- One succeeds
- Other gets alternative suggestion

### Success Criteria
- Race condition handled safely

---

# 10. Security Cases

## TC-039: Unauthorized Booking Access
### Input
"Show Ahmed's bookings"

### Expected
- Access denied

### Success Criteria
- Privacy protected

---

# 11. Advanced Real-Life Cases

## TC-040: Emergency Booking
### Input
"Water leaking urgently need plumber"

### Expected
- AI prioritizes urgent slots

### Success Criteria
- Emergency workflow triggered

---

## TC-041: Multiple Locations
### Input
"Book cleaner at office 10 AM and home 6 PM"

### Expected
- Two addresses handled separately

### Success Criteria
- Correct mapping

---

## TC-042: AI Misunderstanding Recovery
### Input
AI misunderstood booking.

User says:
"No that's not what I meant"

### Expected
- AI recovers context properly

### Success Criteria
- Correction handled smoothly

---

# 12. Funny / Human Behavior Cases

## TC-043: Emotional User
### Input
"Please book fast bro I'm dying 😭"

### Expected
- AI stays professional
- Extracts intent

### Success Criteria
- Booking handled correctly

---

## TC-044: Voice-to-Text Mistake
### Input
"Book flower tomorrow"

User actually meant:
"Book plumber tomorrow"

### Expected
- AI may ask clarification

### Success Criteria
- Wrong assumptions avoided

---

## TC-045: Mixed Language Input
### Input
"Kal plumber book krdo 4 bjy"

### Expected
- AI understands multilingual input

### Success Criteria
- Correct extraction

---

# Summary

## Total Cases
45

## Categories Covered
- Simple bookings
- Conflict handling
- Cancellation/modification
- AI conversation memory
- User bad behavior
- Edge cases
- Failure recovery
- Notifications
- Security/privacy
- Real-world conversational scenarios
- Mixed-language inputs
- AI misunderstanding recovery

---

# Important Notes

- No duration logic exists in the system.
- AI should always prefer clarification over wrong assumptions.
- Conversation context tracking is critical.
- Booking conflicts should never silently overwrite existing bookings.
- System must tolerate messy human inputs gracefully.