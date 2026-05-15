# Implementation Plan - Recreate Home UI

Recreate the AI-themed dashboard UI in `lib/view/home_view.dart` as shown in the provided image.

## User Review Required

> [!IMPORTANT]
> - I will be adding `google_fonts` to `pubspec.yaml` to achieve the premium typography seen in the image.
> - The curved text and background element at the top will be approximated using a `CustomPainter`.
> - I'll use generic profile images and icons that closely match the ones in the screenshot.

## Proposed Changes

### Dependencies

#### [MODIFY] [pubspec.yaml](file:///Users/mudasir/Desktop/bulao_app/pubspec.yaml)
- Add `google_fonts: ^6.2.1` to the dependencies section.

---

### Core UI Implementation

#### [NEW] [home_view.dart](file:///Users/mudasir/Desktop/bulao_app/lib/view/home_view.dart)
- Implement `HomeView` as a `StatelessWidget`.
- **Top Bar**: Custom `Row` with user profile and a dropdown for "Cooper 1.7".
- **Greeting**: "Hello James" with a subtitle.
- **Action Cards**:
  - `LargeCard`: Purple theme, "Talk with Cooper".
  - `SmallCard` (Yellow): "New chat" with a "New" badge.
  - `SmallCard` (Black): "Search by image".
- **Recent Search List**: A section with "See All" and a list of interactive items.

#### [MODIFY] [main.dart](file:///Users/mudasir/Desktop/bulao_app/lib/main.dart)
- Update `MaterialApp` to set `HomeView` as the initial `home` screen.
- Import `lib/view/home_view.dart`.

## Verification Plan

### Automated Tests
- Run `flutter pub get` to ensure dependencies are installed.
- Check for any overflow issues or layout breaks.

### Manual Verification
- Visual comparison of the implemented UI against the provided screenshot.
- Ensure all sections (Header, Cards, List) are present and correctly styled.
