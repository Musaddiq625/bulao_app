import 'package:bulao_app/ai_activity/activity_controller.dart';
import 'package:bulao_app/ai_activity/agent_activity_widget.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/ai_message_header.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/ai_response_bubble.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/chat_input_bar.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/date_indicator.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/user_message_bubble.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/voice_recording_sheet.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:record/record.dart';
import 'package:provider/provider.dart';
import 'package:bulao_app/view_model/controllers/chat_controller.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:genui/genui.dart';
import 'package:delightful_toast/delight_toast.dart';
import 'package:delightful_toast/toast/components/toast_card.dart';
import 'package:confetti/confetti.dart';

class ChatView extends StatefulWidget {
  /// When true, the voice sheet opens automatically as soon as the view loads
  /// (used by the "Talk with Bulao AI" button on Home).
  /// When false (default), voice sheet only opens on user tap.
  final bool autoOpenVoice;

  const ChatView({super.key, this.autoOpenVoice = false});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> with TickerProviderStateMixin {
  late final chatController = Provider.of<ChatController>(context);
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.autoOpenVoice) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _autoOpenVoice());
    }
    _scrollController.addListener(_onScroll);
    _focusNode.addListener(_onFocusChange);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      // Keyboard is appearing, scroll to bottom after a short delay
      Future.delayed(const Duration(milliseconds: 300), () {
        _scrollToBottom();
      });
    }
  }

  bool _isAutoScrolling = false;
  double _lastMaxScrollExtent = 0;

  void _onScroll() {
    if (!_isAutoScrolling) {
      final currentMax = _scrollController.position.maxScrollExtent;
      if (currentMax != _lastMaxScrollExtent &&
          currentMax > _lastMaxScrollExtent) {
        _lastMaxScrollExtent = currentMax;
        _isAutoScrolling = true;
        _scrollController
            .animateTo(
              currentMax,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            )
            .then((_) => _isAutoScrolling = false);
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _lastMaxScrollExtent = _scrollController.position.maxScrollExtent;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );

      // Multiple attempts to catch genUI rendering
      for (int i = 1; i <= 3; i++) {
        Future.delayed(Duration(milliseconds: 300 * i), () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
            );
          }
        });
      }
    }
  }

  // ─── Auto-open logic (from Home button) ────────────────────────────────────

  Future<void> _autoOpenVoice() async {
    // Use record package's hasPermission() — triggers the real iOS AVAudioSession
    // dialog so that microphone shows up in Settings.
    final recorder = AudioRecorder();
    try {
      final hasPermission = await recorder.hasPermission();
      if (!mounted) return;
      if (hasPermission) {
        _showVoiceRecordingSheet();
      }
      // If denied, stay on chat view silently — user can still type.
    } finally {
      await recorder.dispose();
    }
  }

  // ─── Voice sheet (also called from mic button tap) ─────────────────────────

  void _showVoiceRecordingSheet() {
    final chatController = Provider.of<ChatController>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VoiceRecordingSheet(
        onTranscribed: (text) {
          chatController.handleUserMessage(text);
        },
      ),
    );
  }

  // void _showModelSelectionSheet() {
  //   final chatController = Provider.of<ChatController>(context, listen: false);
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.transparent,
  //     builder: (_) => ModelSelectionSheet(
  //       selectedModel: chatController.selectedModel,
  //       onModelSelected: (model) {
  //         chatController.updateModel(model);
  //       },
  //     ),
  //   );
  // }

  Widget _buildProviderCards(List<ServiceProviderModel> providers) {
    return Column(
      children: providers.map((p) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: ListTile(
            leading: CircleAvatar(child: Text(p.rating.toString())),
            title: Text(p.name),
            subtitle: Text(
              '${p.categories.map((e) => e.name.toUpperCase()).join(', ')} • Rating: ${p.rating}\nTotal Reviews: ${p.totalReviews}',
            ),
            isThreeLine: true,
            trailing: IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  RouteConstants.bookings,
                  arguments: {
                    'provider': p,
                    'time': 'Now',
                    'service_type': p.categories.isNotEmpty
                        ? p.categories.first.name
                        : 'Service',
                  },
                );
              },
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    chatController.resetStatus();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: Colors.black,
            ),
          ),
          centerTitle: true,
          title: GestureDetector(
            // onTap: _showModelSelectionSheet,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F1F1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.wb_sunny_outlined,
                    size: 18,
                    color: Colors.black,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    chatController.selectedModel,
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Colors.black,
                    ),
                  ),
                  // const Icon(
                  //   Icons.keyboard_arrow_down,
                  //   size: 18,
                  //   color: Colors.black,
                  // ),
                ],
              ),
            ),
          ),
        ),
        body: Consumer<ChatController>(
          builder: (context, chatController, child) {
            if (chatController.status == ChatStatus.failure &&
                chatController.error != null) {
              final errorMessage = chatController.error ?? 'An error occurred';
              WidgetsBinding.instance.addPostFrameCallback((_) {
                chatController.clearError();
                DelightToastBar(
                  autoDismiss: true,
                  builder: (context) => ToastCard(
                    leading: const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.redAccent,
                      size: 28,
                    ),
                    title: Text(
                      errorMessage,
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ).show(context);
              });
            }
            return SafeArea(
              child: Stack(
                children: [
                  Column(
                    children: [
                      if (chatController.status == ChatStatus.processing)
                        LinearProgressIndicator(
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      Expanded(
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.only(
                            left: 20,
                            right: 20,
                            top: 24,
                            bottom: 120,
                          ),
                          itemCount:
                              chatController.messages.length +
                              (chatController.status ==
                                      ChatStatus.providersDiscovered
                                  ? 1
                                  : 0) +
                              1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return const Padding(
                                padding: EdgeInsets.only(bottom: 24),
                                child: DateIndicator(),
                              );
                            }
                            final msgIndex = index - 1;

                            if (msgIndex < chatController.messages.length) {
                              final msg = chatController.messages[msgIndex];
                              final isUser = msg['isUser'];
                              final content = msg['text'];
                              final isTrace = msg['isTrace'] ?? false;
                              final disableView =
                                  msgIndex !=
                                  chatController.messages.length - 1;

                              if (isUser) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 24),
                                  child: UserMessageBubble(content: content),
                                );
                              } else {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (msgIndex ==
                                        chatController.messages.length - 1)
                                      Consumer<AgentActivityController>(
                                        builder:
                                            (
                                              context,
                                              activityController,
                                              child,
                                            ) {
                                              return Column(
                                                children: [
                                                  AgentActivityWidget(
                                                    activities:
                                                        activityController
                                                            .activities,
                                                  ),
                                                ],
                                              );
                                            },
                                      ),

                                    const AiMessageHeader(
                                      name: 'Bulao Agent',
                                      time: 'Just now',
                                    ),
                                    const SizedBox(height: 12),
                                    AiResponseBubble(
                                      content: content,
                                      isTrace: isTrace,
                                    ),
                                    if (msg['surfaceId'] != null) ...[
                                      const SizedBox(height: 12),
                                      Opacity(
                                        opacity: disableView ? 0.3 : 1.0,
                                        child: AbsorbPointer(
                                          absorbing: disableView,
                                          child: Surface(
                                            surfaceContext: chatController
                                                .surfaceController
                                                .contextFor(msg['surfaceId']),
                                            actionDelegate: ChatActionDelegate(
                                              onAction: (text) {
                                                chatController
                                                    .handleUserMessage(text);
                                                WidgetsBinding.instance
                                                    .addPostFrameCallback(
                                                      (_) => _scrollToBottom(),
                                                    );
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 24),
                                  ],
                                );
                              }
                            } else if (chatController.status ==
                                ChatStatus.providersDiscovered) {
                              return _buildProviderCards(
                                chatController.providers,
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                    ],
                  ),
                  ChatInputBar(
                    controller: _controller,
                    focusNode: _focusNode,
                    onVoicePressed: _showVoiceRecordingSheet,
                    isLoading: chatController.status == ChatStatus.processing,
                    onSend: () {
                      if (_controller.text.trim().isNotEmpty) {
                        chatController.handleUserMessage(
                          _controller.text.trim(),
                        );
                        _controller.clear();
                        FocusManager.instance.primaryFocus?.unfocus();
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => _scrollToBottom(),
                        );
                      }
                    },
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConfettiWidget(
                      confettiController: chatController.confettiController,
                      blastDirectionality: BlastDirectionality.explosive,
                      shouldLoop: false,
                      colors: const [
                        Colors.green,
                        Colors.blue,
                        Colors.pink,
                        Colors.orange,
                        Colors.purple,
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class ChatActionDelegate implements ActionDelegate {
  final Function(String) onAction;

  ChatActionDelegate({required this.onAction});

  @override
  bool handleEvent(
    BuildContext context,
    UiEvent event,
    SurfaceContext genUiContext,
    Widget Function(SurfaceDefinition, Catalog, String, DataContext)
    buildWidget,
  ) {
    if (event is UserActionEvent) {
      String? userInput;
      if (event.context.containsKey('text')) {
        userInput = event.context['text']?.toString();
      } else {
        userInput = event.name;
      }
      if (userInput != null && userInput.isNotEmpty) {
        onAction(userInput);
        return true;
      }
    }
    return false;
  }
}
