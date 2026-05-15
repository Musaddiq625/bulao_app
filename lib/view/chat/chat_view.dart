import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view/chat/widgets/ai_message_header.dart';
import 'package:bulao_app/view/chat/widgets/ai_response_bubble.dart';
import 'package:bulao_app/view/chat/widgets/chat_input_bar.dart';
import 'package:bulao_app/view/chat/widgets/date_indicator.dart';
import 'package:bulao_app/view/chat/widgets/model_selection_sheet.dart';
import 'package:bulao_app/view/chat/widgets/statistics_card.dart';
import 'package:bulao_app/view/chat/widgets/user_message_bubble.dart';
import 'package:bulao_app/view/chat/widgets/voice_recording_sheet.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  String selectedModel = 'Gemini 3.1 Flash-Lite';
  final List<Map<String, dynamic>> _messages = [
    {
      'isUser': false,
      'header': 'Gemini',
      'time': '1 mins ago',
      'content':
          'Well, here\'s the latest statistical data on Indonesia\'s population',
      'type': 'text',
    },
    {
      'isUser': false,
      'type': 'stats',
      'year': '2022',
      'value': '275.5 million',
    },
  ];

  void _showVoiceRecordingSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VoiceRecordingSheet(
        onTranscribed: (text) {
          setState(() {
            _messages.add({
              'isUser': true,
              'content': text,
              'type': 'text',
            });
          });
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
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_horiz, color: Colors.black),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              children: [
                const DateIndicator(),
                const SizedBox(height: 24),
                const UserMessageBubble(
                  content:
                      'Provide statistics on the development of the Indonesian population',
                ),
                const SizedBox(height: 24),
                ..._messages.map((msg) {
                  if (msg['type'] == 'text') {
                    if (msg['isUser']) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: UserMessageBubble(content: msg['content']),
                      );
                    } else {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AiMessageHeader(
                            name: msg['header'] ?? 'Gemini',
                            time: msg['time'] ?? 'Just now',
                          ),
                          const SizedBox(height: 12),
                          AiResponseBubble(content: msg['content']),
                          const SizedBox(height: 24),
                        ],
                      );
                    }
                  } else if (msg['type'] == 'stats') {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: StatisticsCard(
                        year: msg['year'] ?? '2022',
                        value: msg['value'] ?? '',
                      ),
                    );
                  }
                  return const SizedBox();
                }),
                const SizedBox(height: 120), // Space for input bar
              ],
            ),
            ChatInputBar(onVoicePressed: _showVoiceRecordingSheet),
          ],
        ),
      ),
    );
  }
}
