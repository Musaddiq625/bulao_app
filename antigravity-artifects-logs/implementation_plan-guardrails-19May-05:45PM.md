# Goal Description

Implement a multi-layered guardrail system for the Bulao AI agent using the **Semantic Router** pattern. This architecture aims to handle abusive language and irrelevant queries efficiently. It involves:
1. Enabling built-in Google AI safety settings to automatically block toxic/abusive language.
2. Creating a fast, stateless intent classifier (using `gemini-3.1-flash-lite`) to reject out-of-scope queries (e.g., questions about politics or programming) *before* they reach the main booking agent. This saves costs, reduces latency, and protects the main agent from prompt injection.

> [!TIP]
> This pattern is highly regarded in hackathons because it demonstrates cost-efficiency, security, and a strong separation of concerns.

## Proposed Changes

---

### `lib/view_model/services/ai_service.dart`
#### [MODIFY] `AiService`
- **Add Safety Settings:** Update the `_initModel()` method to include `safetySettings` when initializing the main `GenerativeModel`. This will block `HarmCategory.hateSpeech`, `HarmCategory.harassment`, etc., at the API level.
- **Add Router Method:** Create a new method `Future<bool> isQueryValid(String message)`.
  - This method will spin up a lightweight, stateless model (`gemini-3.1-flash-lite`).
  - It will use a strict system prompt: *"You are a routing classifier for a home services app. Analyze the query. If it is about home services, booking, maintenance, or greetings, reply ONLY with 'VALID'. If it is about politics, programming, general knowledge, or completely unrelated topics, reply ONLY with 'OUT_OF_SCOPE'."*
  - It will return `true` if the output contains `VALID`, and `false` otherwise.

---

### `lib/view_model/controllers/chat_controller.dart`
#### [MODIFY] `ChatController`
- **Intercept User Messages:** Update the `handleUserMessage(String text)` function.
- Before calling `_aiService.sendMessageStream(text)`, it will `await _aiService.isQueryValid(text)`.
- **Handle Rejections:** If the router returns `false`, the controller will bypass the main agent and instantly inject a polite fallback message into the chat UI (e.g., *"I am Bulao's AI booking assistant. I can only help you with home services like plumbing, electrical work, or cleaning. How can I assist you with your home today?"*).
- If it returns `true`, the flow proceeds normally to the main agent stream.

## User Review Required

> [!IMPORTANT]
> **Safety Thresholds:** The Google AI API offers different strictness levels for safety filters (Low, Medium, High). I plan to use `HarmBlockThreshold.medium` (blocks medium and high probability of unsafe content). Is this acceptable, or do you want it stricter (`low` threshold blocks almost everything questionable)?

## Open Questions

> [!NOTE]
> 1. Is the proposed fallback message for out-of-scope queries acceptable? Let me know if you want to change the wording.
> 2. Once you approve, I will implement this logic immediately.

## Verification Plan

### Manual Verification
1. I will send a greeting ("Hi"). The router should mark it valid and pass it to the agent.
2. I will send an irrelevant query ("Write a python script"). The router should instantly reject it with the hardcoded fallback message.
3. I will test an abusive phrase to ensure the safety settings block it.
