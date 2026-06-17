import 'dart:async';
import 'dart:math';
import 'package:animated_sidebar_menu/screens/voice_effect_screen.dart';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key});

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen>
    with TickerProviderStateMixin {
  final AudioRecorder _recorder = AudioRecorder();

  bool _isRecording = false;
  bool _isPaused = false;

  Duration _duration = Duration.zero;
  Timer? _timer;

  // Wave animation
  late AnimationController _waveController;
  final List<double> _waveHeights = List.generate(30, (_) => 10.0);
  final Random _random = Random();
  Timer? _waveTimer;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _recorder.dispose();
    _timer?.cancel();
    _waveTimer?.cancel();
    _waveController.dispose();
    super.dispose();
  }

  // ✅ Start recording
  Future<void> _startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return;

    final dir = await getApplicationDocumentsDirectory();
    final path =
        '${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.wav';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 44100,
        numChannels: 1,
      ),
      path: path,
    );

    setState(() {
      _isRecording = true;
      _isPaused = false;
      _duration = Duration.zero;
    });

    // Timer for duration
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _duration += const Duration(seconds: 1));
    });

    // Wave animation timer
    _waveTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted && _isRecording && !_isPaused) {
        setState(() {
          for (int i = 0; i < _waveHeights.length; i++) {
            _waveHeights[i] = 10 + _random.nextDouble() * 60;
          }
        });
      }
    });
  }

  // ✅ Pause recording
  Future<void> _pauseRecording() async {
    if (_isPaused) {
      await _recorder.resume();
      setState(() => _isPaused = false);
    } else {
      await _recorder.pause();
      setState(() {
        _isPaused = true;
        for (int i = 0; i < _waveHeights.length; i++) {
          _waveHeights[i] = 10.0;
        }
      });
    }
  }

  Future<void> _stopRecording() async {
    final path = await _recorder.stop();
    _timer?.cancel();
    _waveTimer?.cancel();

    setState(() {
      _isRecording = false;
      _isPaused = false;
      // ✅ _recordedPath removed — path is used directly below
    });

    if (path != null && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => VoiceEffectsScreen(recordedPath: path),
        ),
      );
    }
  }

  // ✅ Cancel recording
  Future<void> _cancelRecording() async {
    await _recorder.cancel();
    _timer?.cancel();
    _waveTimer?.cancel();
    if (mounted) Navigator.pop(context);
  }

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.toString().padLeft(2, '0');
    final secs = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        foregroundColor: Colors.white,
        title: const Text("Voice Recorder"),
        elevation: 0,
      ),

      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ── STATUS ──
          Text(
            _isRecording
                ? (_isPaused ? "⏸ Paused" : "🔴 Recording...")
                : "Tap to Record",
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 10),

          // ── DURATION ──
          Text(
            _formatDuration(_duration),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),

          const SizedBox(height: 50),

          // ── WAVEFORM ──
          SizedBox(
            height: 100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: List.generate(_waveHeights.length, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 6,
                  height: _waveHeights[i],
                  decoration: BoxDecoration(
                    color: _isRecording && !_isPaused
                        ? Colors.deepPurpleAccent
                        : Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 60),

          // ── RECORD BUTTON ──
          if (!_isRecording)
            GestureDetector(
              onTap: _startRecording,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.deepPurple,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurple.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(Icons.mic, color: Colors.white, size: 40),
              ),
            ),

          const SizedBox(height: 40),

          // ── CONTROLS: Cancel | Stop | Pause ──
          if (_isRecording)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Cancel
                Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.red.shade900,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: _cancelRecording,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Cancel",
                      style: TextStyle(color: Colors.white54),
                    ),
                  ],
                ),

                const SizedBox(width: 30),

                // Stop
                Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.deepPurple,
                      child: IconButton(
                        iconSize: 32,
                        icon: const Icon(Icons.stop, color: Colors.white),
                        onPressed: _stopRecording,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text("Stop", style: TextStyle(color: Colors.white54)),
                  ],
                ),

                const SizedBox(width: 30),

                // Pause
                Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.orange.shade900,
                      child: IconButton(
                        icon: Icon(
                          _isPaused ? Icons.play_arrow : Icons.pause,
                          color: Colors.white,
                        ),
                        onPressed: _pauseRecording,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isPaused ? "Resume" : "Pause",
                      style: const TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}
