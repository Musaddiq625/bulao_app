import 'dart:math';

import 'package:bulao_app/ai_activity/activity_controller.dart';
import 'package:bulao_app/ai_activity/agent_activity_widget.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/ai_message_header.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/ai_response_bubble.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/chat_input_bar.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/date_indicator.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/user_message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:bulao_app/view_model/controllers/chat_controller.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:genui/genui.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/utils/toast_utils.dart';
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
  final ChatInputBarController _chatInputBarController =
      ChatInputBarController();
  int _lastMessageCount = 0;
  bool _isVoiceRecording = false;
  late final List<String> _suggestedPrompts;
  bool sentAnyMessage = false;

  @override
  void initState() {
    super.initState();
    _isVoiceRecording = widget.autoOpenVoice;
    _suggestedPrompts = _generateInitialPrompts(5);
    _focusNode.addListener(_onFocusChange);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  List<String> _generateInitialPrompts(int count) {
    const allPrompts = [
      'Find a trusted cleaner nearby',
      'Book a plumber for today',
      'Schedule an electrician visit',
      'Need urgent electrical help',
    ];

    final shuffled = List<String>.from(allPrompts)..shuffle(Random());
    return shuffled.take(count).toList();
  }

  bool get _hasUserMessage {
    return chatController.messages.any((msg) => msg['isUser'] == true);
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _scrollToBottom();
      });
    }
  }

  bool get _isNearBottom {
    if (!_scrollController.hasClients) return true;
    final position = _scrollController.position;
    return position.pixels >= position.maxScrollExtent - 80;
  }

  void _scrollToBottom({bool animated = true}) {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (animated) {
      _scrollController.animateTo(
        maxScroll,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(maxScroll);
    }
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
            onPressed: () {
              HapticsUtils.lightImpact();
              Navigator.pop(context);
            },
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
                ToastUtils.show(context, errorMessage, isError: true);
              });
            }

            final shouldAutoScroll =
                chatController.messages.length != _lastMessageCount ||
                (chatController.status == ChatStatus.processing &&
                    _isNearBottom);
            if (shouldAutoScroll) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _scrollToBottom(),
              );
            }
            _lastMessageCount = chatController.messages.length;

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
                        child: NotificationListener<SizeChangedLayoutNotification>(
                          onNotification: (notification) {
                            if (_isNearBottom) {
                              WidgetsBinding.instance.addPostFrameCallback(
                                (_) => _scrollToBottom(),
                              );
                            }
                            return false;
                          },
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.only(
                              left: 20,
                              right: 20,
                              top: 24,
                              bottom: 24,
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
                                  return SizeChangedLayoutNotifier(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                          autoPlay:
                                              sentAnyMessage &&
                                              !isUser &&
                                              msgIndex ==
                                                  chatController
                                                          .messages
                                                          .length -
                                                      1 &&
                                              chatController.status !=
                                                  ChatStatus.processing &&
                                              !_isVoiceRecording,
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
                                                    .contextFor(
                                                      msg['surfaceId'],
                                                    ),
                                                actionDelegate: ChatActionDelegate(
                                                  onAction: (text) {
                                                    sentAnyMessage = true;
                                                    setState(() {});
                                                    chatController
                                                        .handleUserMessage(
                                                          text,
                                                        );
                                                    WidgetsBinding.instance
                                                        .addPostFrameCallback(
                                                          (_) =>
                                                              _scrollToBottom(),
                                                        );
                                                  },
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 24),
                                      ],
                                    ),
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
                      ),
                      if (!_hasUserMessage) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _suggestedPrompts.map((prompt) {
                              return GestureDetector(
                                onTap: () {
                                  sentAnyMessage = true;
                                  setState(() {});
                                  HapticsUtils.selectionClick();
                                  if (_isVoiceRecording) {
                                    _chatInputBarController.stopRecording();
                                  }
                                  chatController.handleUserMessage(prompt);
                                  WidgetsBinding.instance.addPostFrameCallback(
                                    (_) => _scrollToBottom(),
                                  );
                                },
                                child: Chip(
                                  backgroundColor: const Color(0xFFF3F4F6),
                                  label: Text(
                                    prompt,
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                      ChatInputBar(
                        textController: _controller,
                        focusNode: _focusNode,
                        controller: _chatInputBarController,
                        autoStartVoice: widget.autoOpenVoice,
                        isLoading:
                            chatController.status == ChatStatus.processing,
                        onVoiceRecordingChanged: (isRecording) {
                          if (_isVoiceRecording != isRecording) {
                            setState(() {
                              _isVoiceRecording = isRecording;
                            });
                          }
                        },
                        onSend: () {
                          sentAnyMessage = true;
                          setState(() {});
                          if (_controller.text.trim().isNotEmpty) {
                            HapticsUtils.mediumImpact();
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
                        onVoiceTranscribed: (text) {
                          sentAnyMessage = true;
                          setState(() {});
                          chatController.handleUserMessage(text);
                          WidgetsBinding.instance.addPostFrameCallback(
                            (_) => _scrollToBottom(),
                          );
                        },
                      ),
                    ],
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
