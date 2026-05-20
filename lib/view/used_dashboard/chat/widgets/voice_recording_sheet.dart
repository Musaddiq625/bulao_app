import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/repo/groq_repo.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/siri_orb_painter.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart'
    show openAppSettings;
import 'package:record/record.dart';

enum _SheetState { requestingPermission, recording, transcribing, denied }

class VoiceRecordingSheet extends StatefulWidget {
  final Function(String) onTranscribed;

  const VoiceRecordingSheet({super.key, required this.onTranscribed});

  @override
  State<VoiceRecordingSheet> createState() => _VoiceRecordingSheetState();
}

class _VoiceRecordingSheetState extends State<VoiceRecordingSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _orbController;
  final AudioRecorder _recorder = AudioRecorder();
  final GroqRepository _groq = GroqRepository();

  _SheetState _state = _SheetState.requestingPermission;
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

    // Kick off permission check + recording immediately
    WidgetsBinding.instance.addPostFrameCallback((_) => _startFlow());
  }

  @override
  void dispose() {
    _orbController.dispose();
    _amplitudeTimer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  // ─── Permission + Recording flow ───────────────────────────────────────────

  Future<void> _startFlow() async {
    // Use the record package's built-in permission API.
    // On iOS this goes through AVAudioSession directly, which:
    //  (a) shows the native system dialog on first use, and
    //  (b) makes the microphone entry appear in Settings > Privacy.
    // permission_handler cannot do this reliably for the microphone.
    final hasPermission = await _recorder.hasPermission();
    if (!mounted) return;

    if (hasPermission) {
      await _startRecording();
    } else {
      // hasPermission() already attempted the request on iOS.
      // If we still don't have it the user denied or it's permanently denied.
      setState(() => _state = _SheetState.denied);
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
      setState(() => _state = _SheetState.recording);

      // Poll amplitude every 80ms for smooth animation
      _amplitudeTimer = Timer.periodic(const Duration(milliseconds: 80), (
        _,
      ) async {
        if (!mounted) return;
        final amp = await _recorder.getAmplitude();
        // amp.current is in dBFS (negative). Map -60..0 dBFS → 0.05..1.0
        final normalized = ((amp.current + 60) / 60).clamp(0.05, 1.0);
        if (mounted) setState(() => _amplitude = normalized);
      });
    } catch (e) {
      debugPrint('VoiceSheet: recording error: $e');
      if (mounted) setState(() => _state = _SheetState.denied);
    }
  }

  Future<void> _stopAndTranscribe() async {
    _amplitudeTimer?.cancel();
    setState(() => _state = _SheetState.transcribing);

    final nav = Navigator.of(context);

    try {
      final path = await _recorder.stop();
      if (path == null) {
        nav.pop();
        return;
      }

      final text = await _groq.transcribe(File(path));

      nav.pop();

      if (text != null && text.trim().isNotEmpty) {
        widget.onTranscribed(text.trim());
      }
    } catch (e) {
      debugPrint('VoiceSheet: transcription error: $e');
      nav.pop();
    }
  }

  Future<void> _cancelRecording() async {
    _amplitudeTimer?.cancel();
    try {
      await _recorder.stop();
    } catch (_) {}
    if (mounted) Navigator.pop(context);
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Stack(
        children: [
          // Close button
          Positioned(
            top: 20,
            right: 20,
            child: IconButton(
              onPressed: _cancelRecording,
              icon: const Icon(Icons.close, color: Colors.white54, size: 28),
            ),
          ),

          // Main content
          switch (_state) {
            _SheetState.requestingPermission => _buildWaiting(
              'Checking microphone...',
            ),
            _SheetState.recording => _buildRecording(),
            _SheetState.transcribing => _buildWaiting('Transcribing...'),
            _SheetState.denied => _buildDenied(),
          },
        ],
      ),
    );
  }

  // ─── Recording UI ──────────────────────────────────────────────────────────

  Widget _buildRecording() {
    return Column(
      children: [
        const SizedBox(height: 20),
        // Handle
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
        const SizedBox(height: 8),
        Text(
          'Tap ✓ when done speaking',
          style: GoogleFonts.outfit(color: Colors.white38, fontSize: 14),
        ),
        const SizedBox(height: 40),

        // Siri Orb — amplitude driven by real mic
        SizedBox(
          height: 200,
          width: 200,
          child: AnimatedBuilder(
            animation: _orbController,
            builder: (_, __) {
              final sine =
                  0.3 + math.sin(_orbController.value * math.pi * 2) * 0.2;
              final displayAmplitude =
                  (_state == _SheetState.recording || _amplitudeTimer != null)
                  ? _amplitude
                  : math.max(_amplitude, sine);

              return CustomPaint(
                painter: SiriOrbPainter(
                  amplitude: displayAmplitude,
                  phase: _orbController.value,
                ),
              );
            },
          ),
        ),

        const Spacer(),

        // Done button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
          child: Center(
            child: GestureDetector(
              onTap: _stopAndTranscribe,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 40,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Waiting / Transcribing UI ─────────────────────────────────────────────

  Widget _buildWaiting(String label) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 160,
            width: 160,
            child: AnimatedBuilder(
              animation: _orbController,
              builder: (_, __) => CustomPaint(
                painter: SiriOrbPainter(
                  amplitude: _amplitude,
                  phase: _orbController.value,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: Colors.white70,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Denied UI ─────────────────────────────────────────────────────────────

  Widget _buildDenied() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.mic_off_rounded, color: Colors.white38, size: 64),
            const SizedBox(height: 24),
            Text(
              'Microphone access required',
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Please enable microphone in your device settings to use voice input.',
              style: GoogleFonts.outfit(color: Colors.white54, fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                await openAppSettings();
              },
              icon: const Icon(Icons.settings_outlined),
              label: Text(
                'Open Settings',
                style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
