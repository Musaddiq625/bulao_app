# Implementation Plan: Dual-Sync Availability System

Resolve scheduling conflicts for both the User and the Service Provider simultaneously using AI-driven reasoning and Firestore data.

## Goal
The AI Agent should be aware of the user's existing bookings and the provider's schedule. It will prioritize providers who are free at the requested time and proactively suggest alternatives if a conflict exists on either side.

## Edge Cases to Handle
1. **User Conflict:** User is already booked (e.g., has a Barber at 2 PM, asks for a Plumber at 2 PM).
2. **Provider Conflict:** Provider is already booked with another user at the requested time.
3. **Double Conflict:** Both user and provider are busy at the requested time.
4. **Buffer Time:** Provider needs at least 30-60 mins between jobs for travel (important for "premium" feel).
5. **Partial Availability:** Provider is free, but only for a duration shorter than the typical job (e.g., 30 mins free, but a Plumber usually needs 2 hours).
6. **No Date Provided:** User says "asap" or "later today" - model must resolve relative time to absolute time.
7. **Multiple Providers:** One provider is busy, another is free. AI should prioritize the free one.

## Proposed Changes

### 1. Booking Service [MODIFY]
Add a method to fetch all bookings for a specific provider on a specific date.
- `Future<List<BookingModel>> getProviderBookings(String providerId, String date)`

### 2. AI Service [MODIFY]
Update the `Decision Agent` to receive scheduling data.
- **Input:** Intent (User's time), User's Bookings, Candidate Providers' Bookings.
- **Logic:** The AI will now analyze "Availability Score" as a primary ranking factor.

### 3. Chat Provider [MODIFY]
Coordinate the data fetching.
- After finding providers, fetch their bookings for the requested date.
- Pass the user's `in-memory bookings` and the fetched `provider bookings` to the `AiService`.

## Verification Plan

### Manual Verification
1. Create a dummy booking for the user at 2 PM.
2. Ask the AI for a service at 2 PM.
3. **Success Criteria:** AI identifies the conflict and says: "I see you have a booking at 2 PM. I found a provider who is free at 3:30 PM instead."

### Automated Tests
- Mock the `BookingService` to return overlapping slots and verify the `Decision Agent` ranking logic.
