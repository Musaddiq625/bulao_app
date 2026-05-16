import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view/chat/widgets/ai_message_header.dart';
import 'package:bulao_app/view/chat/widgets/ai_response_bubble.dart';
import 'package:bulao_app/view/chat/widgets/chat_input_bar.dart';
import 'package:bulao_app/view/chat/widgets/date_indicator.dart';
import 'package:bulao_app/view/chat/widgets/model_selection_sheet.dart';
import 'package:bulao_app/view/chat/widgets/user_message_bubble.dart';
import 'package:bulao_app/view/chat/widgets/voice_recording_sheet.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:bulao_app/view_model/controllers/chat_controller.dart';
import 'package:bulao_app/models/provider_model.dart';
import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/repo/mock_data_service.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  String selectedModel = 'Gemini 3.1 Flash-Lite';
  final TextEditingController _controller = TextEditingController();

  void _showVoiceRecordingSheet() {
    final provider = Provider.of<ChatController>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VoiceRecordingSheet(
        onTranscribed: (text) {
          provider.handleUserMessage(text);
        },
      ),
    );
  }

  void _showModelSelectionSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ModelSelectionSheet(
        selectedModel: selectedModel,
        onModelSelected: (model) {
          setState(() => selectedModel = model);
        },
      ),
    );
  }

  Widget _buildProviderCards(List<ProviderModel> providers) {
    return Column(
      children: providers.map((p) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: ListTile(
            leading: CircleAvatar(child: Text(p.rating.toString())),
            title: Text(p.name),
            subtitle: Text(
              '${p.category} • ${p.distanceKm} km away\nCompleted: ${p.completedJobs} jobs',
            ),
            isThreeLine: true,
            trailing: IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  RouteConstants.booking,
                  arguments: {
                    'provider': p,
                    'time': p.availableSlots.isNotEmpty
                        ? p.availableSlots.first
                        : 'Now',
                    'service_type': p.category,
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          onTap: _showModelSelectionSheet,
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
                  selectedModel,
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.black,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                  color: Colors.black,
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          mini: true,
          backgroundColor: Colors.orangeAccent,
          onPressed: () async {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Populating mock data...')),
            );
            await MockDataService().populateMockProviders();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Mock data populated successfully!'),
                ),
              );
            }
          },
          child: const Icon(Icons.data_saver_on, color: Colors.white),
        ),
      ),
      body: Consumer<ChatController>(
        builder: (context, chatController, child) {
          if (chatController.status == ChatStatus.failure) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(chatController.error ?? 'An error occurred'),
                ),
              );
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

                            if (isUser) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: UserMessageBubble(content: content),
                              );
                            } else {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const AiMessageHeader(
                                    name: 'Bulao Agent',
                                    time: 'Just now',
                                  ),
                                  const SizedBox(height: 12),
                                  AiResponseBubble(
                                    content: content,
                                    isTrace: isTrace,
                                  ),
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
                  onVoicePressed: _showVoiceRecordingSheet,
                  onSend: () {
                    if (_controller.text.trim().isNotEmpty) {
                      chatController.handleUserMessage(_controller.text.trim());
                      _controller.clear();
                      FocusManager.instance.primaryFocus?.unfocus();
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
