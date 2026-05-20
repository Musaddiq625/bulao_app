import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/repo/groq_repo.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/siri_orb_painter.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart'
    show openAppSettings;
import 'package:record/record.dart';

enum _InputMode { text, voice }

enum _VoiceState { starting, recording, transcribing }

class ChatInputBarController {
  void Function()? _stopRecording;

  void stopRecording() {
    _stopRecording?.call();
  }
}

class ChatInputBar extends StatefulWidget {
  final TextEditingController textController;
  final FocusNode? focusNode;
  final VoidCallback onSend;
  final Function(String) onVoiceTranscribed;
  final bool isLoading;
  final bool autoStartVoice;
  final ChatInputBarController? controller;
  final ValueChanged<bool>? onVoiceRecordingChanged;

  const ChatInputBar({
    super.key,
    required this.textController,
    this.focusNode,
    required this.onSend,
    required this.onVoiceTranscribed,
    required this.isLoading,
    this.autoStartVoice = false,
    this.controller,
    this.onVoiceRecordingChanged,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar>
    with SingleTickerProviderStateMixin {
  _InputMode _mode = _InputMode.text;
  _VoiceState _voiceState = _VoiceState.starting;

  late AnimationController _orbController;
  final AudioRecorder _recorder = AudioRecorder();
  final GroqRepository _groq = GroqRepository();

  double _amplitude = 0.1;
  Timer? _amplitudeTimer;
  String? _recordingPath;

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    widget.controller?._stopRecording = _stopRecordingExternally;

    if (widget.autoStartVoice) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onMicTapped());
    }
  }

  @override
  void dispose() {
    widget.controller?._stopRecording = null;
    _orbController.dispose();
    _amplitudeTimer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _onMicTapped() async {
    final hasPermission = await _recorder.hasPermission();
    if (!mounted) return;

    if (hasPermission) {
      HapticsUtils.mediumImpact();
      setState(() {
        _mode = _InputMode.voice;
        _voiceState = _VoiceState.starting;
      });
      widget.onVoiceRecordingChanged?.call(true);
      await _startRecording();
    } else {
      _showPermissionDialog();
    }
  }

  void _stopRecordingExternally() {
    if (_mode == _InputMode.voice) {
      _cancelVoice();
    }
  }

  Future<void> _startRecording() async {
    try {
      final dir = Directory.systemTemp;
      _recordingPath =
          '${dir.path}/bulao_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000),
        path: _recordingPath!,
      );

      if (!mounted) return;
      setState(() => _voiceState = _VoiceState.recording);
      widget.onVoiceRecordingChanged?.call(true);

      _amplitudeTimer = Timer.periodic(const Duration(milliseconds: 80), (
        _,
      ) async {
        if (!mounted) return;
        final amp = await _recorder.getAmplitude();
        final normalized = ((amp.current + 60) / 60).clamp(0.05, 1.0);
        if (mounted) setState(() => _amplitude = normalized);
      });
    } catch (e) {
      debugPrint('ChatInputBar: recording error: $e');
      if (mounted) _cancelVoice();
    }
  }

  Future<void> _cancelVoice() async {
    HapticsUtils.lightImpact();
    _amplitudeTimer?.cancel();
    _amplitudeTimer = null;
    try {
      await _recorder.stop();
    } catch (_) {}
    if (mounted) {
      setState(() {
        _mode = _InputMode.text;
        _amplitude = 0.1;
      });
      widget.onVoiceRecordingChanged?.call(false);
    }
  }

  Future<void> _sendVoice() async {
    if (_voiceState == _VoiceState.transcribing) return;
    _amplitudeTimer?.cancel();
    _amplitudeTimer = null;
    setState(() => _voiceState = _VoiceState.transcribing);

    try {
      final path = await _recorder.stop();
      if (path == null) {
        if (mounted)
          setState(() {
            _mode = _InputMode.text;
            _voiceState = _VoiceState.starting;
          });
        return;
      }

      final text = await _groq.transcribe(File(path));

      if (mounted) {
        setState(() {
          _mode = _InputMode.text;
          _voiceState = _VoiceState.starting;
          _amplitude = 0.1;
        });
        widget.onVoiceRecordingChanged?.call(false);
        if (text != null && text.trim().isNotEmpty) {
          widget.onVoiceTranscribed(text.trim());
        }
      }
    } catch (e) {
      debugPrint('ChatInputBar: transcription error: $e');
      if (mounted)
        setState(() {
          _mode = _InputMode.text;
          _voiceState = _VoiceState.starting;
        });
    }
  }

  void _showPermissionDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Microphone Access Required',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Please enable microphone in device settings to use voice input.',
          style: GoogleFonts.outfit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.outfit()),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await openAppSettings();
            },
            child: Text('Settings', style: GoogleFonts.outfit()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottomInset),
      child: Opacity(
        opacity: widget.isLoading ? 0.5 : 1.0,
        child: AbsorbPointer(
          absorbing: widget.isLoading,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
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
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _mode == _InputMode.text
                        ? _buildTextRow()
                        : _buildVoiceRow(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _mode == _InputMode.text
                    ? () {
                        HapticsUtils.mediumImpact();
                        widget.onSend();
                      }
                    : () {
                        HapticsUtils.mediumImpact();
                        _sendVoice();
                      },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: _voiceState == _VoiceState.transcribing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textPrimary,
                          ),
                        )
                      : const Icon(
                          Icons.send_rounded,
                          color: AppColors.textPrimary,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextRow() {
    return Row(
      key: const ValueKey('text'),
      children: [
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: widget.textController,
            focusNode: widget.focusNode,
            decoration: InputDecoration(
              hintText: 'Ask anything here..',
              hintStyle: GoogleFonts.outfit(
                color: Colors.grey[400],
                fontSize: 16,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            style: GoogleFonts.outfit(color: Colors.black87, fontSize: 16),
            onSubmitted: (_) => widget.onSend(),
          ),
        ),
        GestureDetector(
          onTap: _onMicTapped,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mic_none_outlined,
              size: 22,
              color: AppColors.accent,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVoiceRow() {
    final isTranscribing = _voiceState == _VoiceState.transcribing;

    return Row(
      key: const ValueKey('voice'),
      children: [
        const SizedBox(width: 4),
        // Small Siri orb or transcribing spinner
        SizedBox(
          width: 48,
          height: 48,
          child: isTranscribing
              ? const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.accent,
                    ),
                  ),
                )
              : AnimatedBuilder(
                  animation: _orbController,
                  builder: (_, __) => CustomPaint(
                    painter: SiriOrbPainter(
                      amplitude: _amplitude,
                      phase: _orbController.value,
                    ),
                  ),
                ),
        ),
        const SizedBox(width: 10),
        // Status text + wave bars
        Expanded(
          child: isTranscribing
              ? Text(
                  'Transcribing...',
                  style: GoogleFonts.outfit(
                    color: Colors.grey[500],
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Listening...',
                      style: GoogleFonts.outfit(
                        color: Colors.black87,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedBuilder(
                      animation: _orbController,
                      builder: (_, __) => _buildWaveBars(),
                    ),
                  ],
                ),
        ),
        // Cancel button
        GestureDetector(
          onTap: isTranscribing ? null : _cancelVoice,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.close_rounded,
              size: 20,
              color: isTranscribing ? Colors.grey[300] : Colors.grey[600],
            ),
          ),
        ),
        const SizedBox(width: 2),
      ],
    );
  }

  Widget _buildWaveBars() {
    const barCount = 5;
    const maxHeight = 14.0;
    const minHeight = 4.0;

    return SizedBox(
      height: maxHeight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(barCount, (i) {
          final phase = _orbController.value + i / barCount;
          final t = math.sin(phase * math.pi * 2).abs();
          final amplitudeBoost = (_amplitude - 0.05) / 0.95;
          final height =
              minHeight +
              (maxHeight - minHeight) * t * amplitudeBoost.clamp(0.0, 1.0);
          return Container(
            width: 3,
            height: math.max(minHeight, height),
            margin: const EdgeInsets.only(right: 3),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.5 + 0.5 * t),
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      ),
    );
  }
}
