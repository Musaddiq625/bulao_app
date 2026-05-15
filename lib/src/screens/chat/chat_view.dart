import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> with TickerProviderStateMixin {
  String selectedModel = 'Cooper 1.7';
  final List<Map<String, dynamic>> _messages = [
    {
      'isUser': false,
      'header': 'Cooper',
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

  late AnimationController _voiceAnimationController;
  double _amplitude = 0.2;

  @override
  void initState() {
    super.initState();
    _voiceAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _voiceAnimationController.dispose();
    super.dispose();
  }

  void _showVoiceRecordingSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          // Simulate amplitude changes
          Future.delayed(const Duration(milliseconds: 100), () {
            if (mounted) {
              setSheetState(() {
                _amplitude = 0.3 + (math.Random().nextDouble() * 0.7);
              });
            }
          });

          return Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: const BoxDecoration(
              color: Color(0xFF121212),
              borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    const SizedBox(height: 20),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Listening...',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 40),
                    // Custom Siri-like Orb Animation
                    SizedBox(
                      height: 200,
                      width: 200,
                      child: AnimatedBuilder(
                        animation: _voiceAnimationController,
                        builder: (context, child) {
                          return CustomPaint(
                            painter: SiriOrbPainter(
                              amplitude: _amplitude,
                              phase: _voiceAnimationController.value,
                            ),
                          );
                        },
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 40,
                      ),
                      child: Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2DFFF),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFE2DFFF,
                                ).withValues(alpha: 0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: IconButton(
                            onPressed: () {
                              // Simulate Whisper AI transcription
                              setState(() {
                                _messages.add({
                                  'isUser': true,
                                  'content':
                                      'Can you show me the growth projection for 2025?',
                                  'type': 'text',
                                });
                              });
                              Navigator.pop(context);
                            },
                            icon: const Icon(
                              Icons.check,
                              size: 40,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 20,
                  right: 20,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white54,
                      size: 28,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showModelSelectionSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Select AI Model',
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 24),
            _buildModelItem(
              'Cooper 1.7',
              'Advanced reasoning & coding',
              Icons.bolt_rounded,
              const Color(0xFFE2DFFF),
            ),
            const SizedBox(height: 12),
            _buildModelItem(
              'Cooper 1.0',
              'Fast & efficient for daily tasks',
              Icons.flash_on_rounded,
              const Color(0xFFFEF3C7),
            ),
            const SizedBox(height: 12),
            _buildModelItem(
              'Cooper Pro',
              'Creative writing & deep analysis',
              Icons.auto_awesome_rounded,
              const Color(0xFF1E1E1E),
              isDark: true,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildModelItem(
    String name,
    String desc,
    IconData icon,
    Color color, {
    bool isDark = false,
  }) {
    final isSelected = selectedModel == name;
    return GestureDetector(
      onTap: () {
        setState(() => selectedModel = name);
        Navigator.pop(context);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: isDark ? 0.9 : 1.0)
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey[200]!,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.2)
                    : Colors.white.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isDark ? Colors.white : Colors.black87,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark && isSelected
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                  Text(
                    desc,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: isDark && isSelected
                          ? Colors.white70
                          : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: isDark ? Colors.white : Colors.black87,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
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
                _buildDateIndicator(),
                const SizedBox(height: 24),
                _buildUserMessage(
                  'Provide statistics on the development of the Indonesian population',
                ),
                const SizedBox(height: 24),
                ..._messages.map((msg) {
                  if (msg['type'] == 'text') {
                    if (msg['isUser']) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: _buildUserMessage(msg['content']),
                      );
                    } else {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildAIMessageHeader(
                            msg['header'] ?? 'Cooper',
                            msg['time'] ?? 'Just now',
                          ),
                          const SizedBox(height: 12),
                          _buildAIResponseBubble(msg['content']),
                          const SizedBox(height: 24),
                        ],
                      );
                    }
                  } else if (msg['type'] == 'stats') {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: _buildStatisticsCard(
                        msg['year'] ?? '2022',
                        msg['value'] ?? '',
                      ),
                    );
                  }
                  return const SizedBox();
                }),
                const SizedBox(height: 120), // Space for input bar
              ],
            ),
            _buildBottomInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildDateIndicator() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          'Today',
          style: GoogleFonts.outfit(
            color: Colors.grey[600],
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildUserMessage(String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const CircleAvatar(
              radius: 12,
              backgroundImage: NetworkImage(
                'https://i.pravatar.cc/150?u=james',
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Me',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color(0xFFE2DFFF),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          child: Text(
            content,
            style: GoogleFonts.outfit(
              fontSize: 16,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAIMessageHeader(String name, String time) {
    return Row(
      children: [
        const Icon(Icons.wb_sunny_outlined, size: 20),
        const SizedBox(width: 8),
        Text(
          name,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const Spacer(),
        Text(
          time,
          style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey[500]),
        ),
      ],
    );
  }

  Widget _buildAIResponseBubble(String content) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        content,
        style: GoogleFonts.outfit(
          fontSize: 16,
          color: Colors.black87,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildStatisticsCard(String year, String value) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            year,
            style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildBar(height: 60, color: const Color(0xFFFEF3C7)),
              _buildBar(height: 100, color: const Color(0xFFE2DFFF)),
              _buildBar(height: 110, color: const Color(0xFFFEF3C7)),
              _buildBar(height: 140, color: const Color(0xFFE2DFFF)),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Just now',
            style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildBar({required double height, required Color color}) {
    return Container(
      width: 45,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _buildBottomInputBar() {
    return Positioned(
      bottom: 24,
      left: 20,
      right: 20,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(35),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ask anything here..',
                      style: GoogleFonts.outfit(
                        color: Colors.grey[400],
                        fontSize: 16,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _showVoiceRecordingSheet,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F1F1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mic_none_outlined,
                        size: 22,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFE2DFFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.send_rounded, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}

class SiriOrbPainter extends CustomPainter {
  final double amplitude;
  final double phase;

  SiriOrbPainter({required this.amplitude, required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 3;

    // Draw multiple layers of colored blobs
    final layers = [
      {'color': const Color(0xFF6C63FF).withValues(alpha: 0.6), 'speed': 1.0},
      {'color': const Color(0xFFE2DFFF).withValues(alpha: 0.5), 'speed': 1.5},
      {'color': const Color(0xFFFEF3C7).withValues(alpha: 0.4), 'speed': 0.8},
      {'color': Colors.cyan.withValues(alpha: 0.4), 'speed': 1.2},
    ];

    for (var i = 0; i < layers.length; i++) {
      final layer = layers[i];
      final currentPhase = (phase * (layer['speed'] as double) + i * 0.5) % 1.0;
      final radius =
          baseRadius *
          (0.8 + 0.4 * math.sin(currentPhase * 2 * math.pi)) *
          (1 + amplitude * 0.5);

      paint.color = layer['color'] as Color;

      final offset = Offset(
        15 * math.cos(currentPhase * 2 * math.pi + i),
        15 * math.sin(currentPhase * 2 * math.pi * 1.5 + i),
      );

      canvas.drawCircle(center + offset, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SiriOrbPainter oldDelegate) {
    return oldDelegate.amplitude != amplitude || oldDelegate.phase != phase;
  }
}
