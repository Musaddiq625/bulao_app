# Implementation Plan - Chat UI Recreation

Create a high-fidelity Chat UI in `lib/view/chat_view.dart` and connect it to the "New chat" card in `HomeView`.

## User Review Required

> [!IMPORTANT]
> - I will implement a static version of the chat for now to match the "exact same design" shown in the image.
> - The bar chart in the statistics card will be built using custom containers to match the aesthetic precisely.
> - The navigation will use standard `Navigator.push`.

## Proposed Changes

### Navigation

#### [MODIFY] [home_view.dart](file:///Users/mudasir/Desktop/bulao_app/lib/view/home_view.dart)
- Wrap the "New chat" card in a `GestureDetector` or `InkWell` to navigate to `ChatView`.

---

### Chat UI Implementation

#### [NEW] [chat_view.dart](file:///Users/mudasir/Desktop/bulao_app/lib/view/chat_view.dart)
- **Top Bar**: Custom `AppBar` replacement with back button, centered Cooper dropdown, and more options.
- **Message List**:
    - User message with lavender bubble and profile pic.
    - AI message with Cooper icon and timestamp.
    - **Statistics Card**: A specialized message component showing "275.5 million" and a stylized bar chart.
- **Input Bar**:
    - Rounded text field with "Ask anything here.."
    - Floating action button for "+" (purple).
    - Vertical floating action bar (dark) with utility icons (Image, Audio).

---

## Verification Plan

### Automated Tests
- Ensure `ChatView` is correctly imported in `HomeView`.
- Check for layout overflows, especially with the floating buttons on different screen sizes.

### Manual Verification
- Click "New chat" on the home screen and verify it opens the Chat UI.
- Visually compare the chat bubbles, chart card, and input bar with the screenshot.
