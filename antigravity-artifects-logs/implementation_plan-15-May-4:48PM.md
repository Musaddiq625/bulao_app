# Splash Screen Theme Update

The goal is to align the `SplashView` with the premium, modern aesthetic established in `ChatView` and `HomeView`. This includes updating typography, colors, and adding a signature animation.

## User Review Required

> [!IMPORTANT]
> The splash screen will now feature the same Siri-style orb animation seen in the voice recording sheet of the chat view. This provides a cohesive "AI" identity from the moment the app starts.

## Proposed Changes

### UI & UX Enhancement

#### [MODIFY] [splash_screen.dart](file:///Users/mudasir/Desktop/bulao_app/lib/src/screens/splash_screen.dart)
- Update background to `0xFFFBFBFB`.
- Implement `GoogleFonts.outfit` for all text.
- Replace the static icon with a refined version of the `SiriOrbPainter` for a dynamic "waking up" AI feel.
- Style the app name with bold typography and a subtle letter spacing.
- Add a "version" or "loading" indicator at the bottom to fill out the premium look.

## Verification Plan

### Automated Tests
- I will verify the code compiles and follows the Flutter widget structure.
- I will check that all imported packages (like `google_fonts`) are correctly used.

### Manual Verification
- The user can run the app to see the new animated splash screen transition smoothly into the main application.
