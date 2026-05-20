import 'package:bulao_app/view_model/services/tts_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AiResponseBubble extends StatefulWidget {
  final String content;
  final bool isTrace;
  final bool autoPlay;

  const AiResponseBubble({
    super.key,
    required this.content,
    this.isTrace = false,
    this.autoPlay = false,
  });

  @override
  State<AiResponseBubble> createState() => _AiResponseBubbleState();
}

class _AiResponseBubbleState extends State<AiResponseBubble> {
  final _ttsService = TtsService();
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay && widget.content.trim().isNotEmpty) {
      _startSpeak();
    }
  }

  @override
  void didUpdateWidget(AiResponseBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.autoPlay &&
        widget.content.trim().isNotEmpty &&
        widget.content != oldWidget.content &&
        !_isPlaying) {
      _startSpeak();
    }
  }

  @override
  void dispose() {
    if (_isPlaying) {
      _ttsService.stop();
    }
    super.dispose();
  }

  void _startSpeak() {
    _ttsService.speak(
      widget.content,
      onStateChanged: (isPlaying) {
        if (mounted) {
          setState(() {
            _isPlaying = isPlaying;
          });
        }
      },
    );
  }

  void _toggleSpeak() {
    if (_isPlaying) {
      _ttsService.stop();
      _isPlaying = false;
      setState(() {});
    } else {
      _startSpeak();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.isTrace ? Colors.black87 : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: widget.isTrace
            ? Border.all(color: Colors.greenAccent, width: 1.5)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.content,
            style: widget.isTrace
                ? const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13.0,
                    color: Colors.white,
                  )
                : GoogleFonts.outfit(
                    fontSize: 16,
                    color: Colors.black87,
                    height: 1.4,
                  ),
          ),
          if (!widget.isTrace && widget.content.isNotEmpty) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.bottomRight,
              child: InkWell(
                onTap: _toggleSpeak,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    _isPlaying ? Icons.stop_circle : Icons.volume_up_rounded,
                    size: 20,
                    color: _isPlaying
                        ? Colors.redAccent
                        : const Color(0xFF6C63FF),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
