import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:share_plus/share_plus.dart';
import '../models/scan_model.dart';

class VoiceScreen extends StatefulWidget {
  final ScanModel scan;

  const VoiceScreen({super.key, required this.scan});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen>
    with SingleTickerProviderStateMixin {
  final FlutterTts _flutterTts = FlutterTts();

  bool _isPlaying = false;
  bool _isPaused = false;
  double _volume = 1.0;
  double _pitch = 1.0;
  double _rate = 0.5;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _initTts();
  }

  Future<void> _initTts() async {
    try {
      var isAvailable = await _flutterTts.isLanguageAvailable("en-US");
      debugPrint("TTS Available: $isAvailable");

      if (isAvailable) {
        await _flutterTts.setLanguage("en-US");
      } else {
        // fallback language
        await _flutterTts.setLanguage("en");
      }

      await _flutterTts.setVolume(_volume);
      await _flutterTts.setPitch(_pitch);
      await _flutterTts.setSpeechRate(_rate);

      _flutterTts.setStartHandler(() {
        debugPrint("TTS Started");
        if (mounted) setState(() => _isPlaying = true);
      });

      _flutterTts.setCompletionHandler(() {
        debugPrint("TTS Completed");
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _isPaused = false;
          });
        }
      });

      _flutterTts.setCancelHandler(() {
        debugPrint("TTS Cancelled");
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _isPaused = false;
          });
        }
      });

      _flutterTts.setErrorHandler((message) {
        debugPrint("TTS Error: $message");
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _isPaused = false;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("TTS Error: $message")));
        }
      });

      debugPrint("TTS Init Success ");
    } catch (e) {
      debugPrint("TTS Init Failed : $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("TTS Init Failed: $e")));
      }
    }
  }

  Future<void> _speak() async {
    try {
      await _flutterTts.setVolume(_volume);
      await _flutterTts.setPitch(_pitch);
      await _flutterTts.setSpeechRate(_rate);

      final result = await _flutterTts.speak(widget.scan.text);

      if (result == 1) {
        setState(() {
          _isPlaying = true;
          _isPaused = false;
        });
      }
    } catch (e) {
      debugPrint("Speak error: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Could not play voice: $e")));
      }
    }
  }

  Future<void> _pause() async {
    await _flutterTts.pause();
    setState(() {
      _isPlaying = false;
      _isPaused = true;
    });
  }

  Future<void> _stop() async {
    await _flutterTts.stop();
    setState(() {
      _isPlaying = false;
      _isPaused = false;
    });
  }

  void _shareText() {
    Share.share(widget.scan.text, subject: 'Scanned Text - OCR Scanner');
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: const Text("Voice Reader"),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareText,
            tooltip: 'Share',
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// ── SCANNED TEXT CARD ──
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Text(
                    widget.scan.text.isEmpty
                        ? "No text available"
                        : widget.scan.text,
                    style: const TextStyle(fontSize: 16, height: 1.7),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            /// ── VOICE SETTINGS ──
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Speed
                  Row(
                    children: [
                      const Icon(Icons.speed, color: Colors.deepPurple),
                      const SizedBox(width: 10),
                      const Text(
                        "Speed",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Expanded(
                        child: Slider(
                          value: _rate,
                          min: 0.2,
                          max: 1.0,
                          divisions: 8,
                          activeColor: Colors.deepPurple,
                          onChanged: (val) => setState(() => _rate = val),
                        ),
                      ),
                    ],
                  ),

                  // Pitch
                  Row(
                    children: [
                      const Icon(Icons.graphic_eq, color: Colors.deepPurple),
                      const SizedBox(width: 10),
                      const Text(
                        "Pitch",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Expanded(
                        child: Slider(
                          value: _pitch,
                          min: 0.5,
                          max: 2.0,
                          divisions: 6,
                          activeColor: Colors.deepPurple,
                          onChanged: (val) => setState(() => _pitch = val),
                        ),
                      ),
                    ],
                  ),

                  // Volume
                  Row(
                    children: [
                      const Icon(Icons.volume_up, color: Colors.deepPurple),
                      const SizedBox(width: 10),
                      const Text(
                        "Volume",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Expanded(
                        child: Slider(
                          value: _volume,
                          min: 0.0,
                          max: 1.0,
                          divisions: 10,
                          activeColor: Colors.deepPurple,
                          onChanged: (val) => setState(() => _volume = val),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            /// ── VOICE CONTROL BUTTONS ──
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Stop button
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.red.shade100,
                  child: IconButton(
                    icon: const Icon(Icons.stop, color: Colors.red),
                    onPressed: _stop,
                  ),
                ),

                const SizedBox(width: 20),

                ScaleTransition(
                  scale: _isPlaying
                      ? _pulseAnimation
                      : const AlwaysStoppedAnimation(1.0),
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.deepPurple,
                    child: IconButton(
                      iconSize: 36,
                      icon: Icon(
                        _isPlaying
                            ? Icons.pause
                            : (_isPaused ? Icons.play_arrow : Icons.mic),
                        color: Colors.white,
                      ),
                      onPressed: () {
                        if (_isPlaying) {
                          _pause();
                        } else {
                          _speak();
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(width: 20),

                // Share button
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.green.shade100,
                  child: IconButton(
                    icon: const Icon(Icons.share, color: Colors.green),
                    onPressed: _shareText,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Status text
            Text(
              _isPlaying
                  ? "🔊 Speaking..."
                  : (_isPaused ? "⏸ Paused" : "Tap mic to speak"),
              style: TextStyle(
                color: _isPlaying ? Colors.deepPurple : Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
