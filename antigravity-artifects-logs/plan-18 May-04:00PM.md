# Implementation Plan - Categorized Firestore Service Providers Seeding

This plan outlines the design and implementation steps to add a new function and user-interface trigger to seed mock service provider data into Firestore according to a category-centric data model.

## User Review Required

> [!IMPORTANT]
> **Firestore Schema Mapping**:
> We are organizing service providers under category-specific paths:
> 1. `/services/{serviceId}`: Document ID is `snake_case_svc_id`, containing `{ "name": "Category Display Name" }`.
> 2. `/categorized_providers/{serviceId}/providers/{providerId}`: Subcollection containing the provider document.
> 
> **Exact Keys Enforcement**:
> As requested, all written provider documents in this structure will use exactly the camelCase fields:
> `name`, `businessName`, `phone`, `email`, `profileImage`, `description`, `categories`, `services`, `rating`, `totalReviews`, `reliabilityScore`, `basePrice`, `hourlyRate`, `emergencyAvailable`, `latitude`, `longitude`, `skills`.
> Other keys like `user_id`, `availability`, etc. will be excluded to follow the strict field requirements.

## Proposed Changes

---

### 1. Repository Update: Service Provider Repository

#### [MODIFY] [service_provider_repo.dart](file:///Users/musaddiq/Documents/GitHub/bulao_app/lib/repo/service_provider_repo.dart)

We will introduce a new method `seedCategorizedProviders()` in `ServiceProviderRepo` that:
- Iterates over all mock providers.
- Maps their `categories` (using a helper to generate `serviceId` like `plumber_svc_id` and name `Plumber`).
- Writes to `/services/{serviceId}` if not already written.
- Writes to `/categorized_providers/{serviceId}` to establish the parent document.
- Writes to `/categorized_providers/{serviceId}/providers/{providerId}` with a document containing the exact camelCase keys required.

```dart
// Helper code to map ServiceCategory to serviceId and Display Name:
String _getServiceId(ServiceCategory category) {
  final name = category.name;
  final snakeCase = name.replaceAllMapped(
    RegExp(r'(?<=[a-z])[A-Z]'),
    (Match m) => '_${m.group(0)!.toLowerCase()}',
  ).toLowerCase();
  return '${snakeCase}_svc_id';
}

String _getCategoryDisplayName(ServiceCategory category) {
  switch (category) {
    case ServiceCategory.plumber: return 'Plumber';
    case ServiceCategory.electrician: return 'Electrician';
    case ServiceCategory.acTechnician: return 'AC Technician';
    case ServiceCategory.mechanic: return 'Mechanic';
    case ServiceCategory.cleaner: return 'Cleaner';
    case ServiceCategory.tutor: return 'Tutor';
    case ServiceCategory.beautician: return 'Beautician';
    case ServiceCategory.carpenter: return 'Carpenter';
    case ServiceCategory.painter: return 'Painter';
    case ServiceCategory.driver: return 'Driver';
    case ServiceCategory.applianceRepair: return 'Appliance Repair';
    case ServiceCategory.other: return 'Other';
  }
}
```

---

### 2. UI Update: Seeding Buttons

#### [MODIFY] [home_view.dart](file:///Users/musaddiq/Documents/GitHub/bulao_app/lib/view/home/home_view.dart)

We will uncomment/reintroduce the floating action button triggering functionality on the `HomeView` but upgrade it to support both seeding flows in a clean and beautiful floating bottom sheet or expandable speed dial, letting developers trigger:
- **Seed Standard Collection** (`/service_providers`)
- **Seed Categorized Collections** (`/services` & `/categorized_providers`)

We will use beautiful icons, premium styles (Outfit typography, harmonious HSL-based colors, and glassmorphic micro-animations) to match Bulao AI's existing aesthetic.

---

## Verification Plan

### Automated / Direct Verification
- Run a verify script or check the Firebase console/emulator to ensure the collections structure is properly established.
- Verify exact camelCase keys are generated.

### Manual Verification
- Launch the application and click the new "Categorized Mock Data" button.
- Verify Firestore console shows the `/services` and `/categorized_providers` structures.
