# Implementation Plan - Integrating GenUI for Interactive Buttons

This plan details the steps to integrate the `genui` package in the Bulao App. It enables the AI service coordinator to dynamically generate interactive option buttons (for timings, locations, service selection, and conflict options) and allows users to tap these buttons to send inputs directly to the chat.

## User Review Required

> [!IMPORTANT]
> The AI will generate GenUI components (such as buttons) embedded within its response text as standard markdown JSON blocks. These will be parsed post-stream, stripped from the displayed text, and rendered as rich interactive Flutter buttons below the text bubble.

## Proposed Changes

### AI Service Coordination

#### [MODIFY] [ai_service.dart](file:///Users/musaddiq/Documents/GitHub/bulao_app/lib/view_model/services/ai_service.dart)
- Update system instruction content to guide the model on producing A2UI compliant JSON blocks.
- Provide a schema template for creating a surface and updating components to render interactive buttons (such as selection menus for locations, timings, services, and conflict resolutions).

---

### Chat State & Controller

#### [MODIFY] [chat_controller.dart](file:///Users/musaddiq/Documents/GitHub/bulao_app/lib/view_model/controllers/chat_controller.dart)
- Import `package:genui/genui.dart`.
- Initialize `SurfaceController` in the `ChatController` using the basic catalog (`BasicCatalogItems.asCatalog()`).
- Modify `handleUserMessage` to parse the final response text:
  1. Use `JsonBlockParser.parseJsonBlocks` to extract GenUI messages.
  2. Use `JsonBlockParser.stripJsonBlock` to remove the JSON blocks from the displayed text.
  3. Feed valid GenUI message JSON maps into `surfaceController.handleMessage(A2uiMessage.fromJson(block))`.
  4. Track the active `surfaceId` in the corresponding message item map to associate it with the chat message bubble.

---

### User Interface

#### [MODIFY] [chat_view.dart](file:///Users/musaddiq/Documents/GitHub/bulao_app/lib/view/used_dashboard/chat/chat_view.dart)
- Import `package:genui/genui.dart`.
- Define `ChatActionDelegate` which implements `ActionDelegate` to intercept button tap events (`UserActionEvent`).
- When a button is tapped, dispatch its event text (the option content) as the chat input via `chatController.handleUserMessage`.
- Update `ListView.builder` inside `ChatView` so that if `msg['surfaceId'] != null`, it renders the `Surface` widget with its matching `surfaceContext` from `chatController.surfaceController.contextFor(surfaceId)` right below the AI's response text bubble.

## Verification Plan

### Automated Tests
- Run `flutter test` to ensure existing tests pass.
- Run `flutter build ios --no-codesign` or compile/run project check to confirm build cleanliness.

### Manual Verification
- Start the app, open the chat screen, and send messages requiring service selection, timings, or conflict choices (e.g., "I need an AC repair").
- Check that the buttons render correctly beneath the response text.
- Click a button and verify that it sends the correct text input to the chat and triggers the next AI response.
