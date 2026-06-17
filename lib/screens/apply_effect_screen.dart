import 'package:animated_sidebar_menu/models/save_voice_model.dart';
import 'package:animated_sidebar_menu/screens/save_voices_screens.dart';
import 'package:animated_sidebar_menu/services/audio_effect_service.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';

import '../services/voice_storage_service.dart';

class ApplyEffectScreen extends StatefulWidget {
  final String effectPath;
  final String effectName;
  final String effectIcon;
  final Color effectColor;
  final double speed;
  final double pitch;

  const ApplyEffectScreen({
    super.key,
    required this.effectPath,
    required this.effectName,
    required this.effectIcon,
    required this.effectColor,
    required this.speed,
    required this.pitch,
  });

  @override
  State<ApplyEffectScreen> createState() => _ApplyEffectScreenState();
}

class _ApplyEffectScreenState extends State<ApplyEffectScreen>
    with SingleTickerProviderStateMixin {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  bool _isSaved = false;
  bool _isSharing = false;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (mounted) setState(() => _isPlaying = false);
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player.pause();
      if (mounted) setState(() => _isPlaying = false);
    } else {
      await _player.setFilePath(widget.effectPath);
      await _player.setSpeed(widget.speed);
      await _player.setPitch(widget.pitch);
      await _player.play();
      if (mounted) setState(() => _isPlaying = true);
    }
  }

  Future<void> _saveVoice() async {
    if (!mounted) return;

    final nameController = TextEditingController(
      text: '${widget.effectName} Voice',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text("Save Voice", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: nameController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Enter voice name",
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: Colors.white10,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            child: const Text("Save"),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (confirmed != true) return;

    final voice = SavedVoice(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: nameController.text.trim().isEmpty
          ? '${widget.effectName} Voice'
          : nameController.text.trim(),
      path: widget.effectPath,
      category: 'effect',
      effectName: widget.effectName,
      effectIcon: widget.effectIcon,
      savedAt: DateTime.now(),
      speed: widget.speed,
      pitch: widget.pitch,
    );

    await VoiceStorageService.saveVoice(voice);

    if (!mounted) return;

    setState(() => _isSaved = true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: const Text("Voice saved successfully!"),
        backgroundColor: Colors.deepPurple,
        action: SnackBarAction(
          label: "View All",
          textColor: Colors.white,
          onPressed: () {
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SavedVoicesScreen()),
              );
            }
          },
        ),
      ),
    );
  }

  Future<void> _shareAudio() async {
    if (!mounted) return;
    setState(() => _isSharing = true);

    try {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 3),
            content: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Text("Applying ${widget.effectName} effect..."), // ✅ works now
              ],
            ),
            backgroundColor: Colors.deepPurple,
          ),
        );
      }

      final effectedPath = await AudioEffectService.applyEffect(
        inputPath: widget.effectPath,
        speed: widget.speed,
        pitch: widget.pitch,
        effectName: widget.effectName,
      );

      if (!mounted) return;

      //  Share as mp3 — works on WhatsApp
      await Share.shareXFiles(
        [XFile(effectedPath, mimeType: 'audio/mpeg')],
        subject: '${widget.effectName} Voice',
        text: 'My voice with ${widget.effectName} effect! 🎙️',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text("Share failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        foregroundColor: Colors.white,
        title: Text("${widget.effectName} Effect"),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _isSaved ? Icons.bookmark : Icons.bookmark_border,
              color: _isSaved ? Colors.deepPurpleAccent : Colors.white,
            ),
            onPressed: _isSaved ? null : _saveVoice,
            tooltip: 'Save',
          ),
          IconButton(
            icon: _isSharing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.share),
            onPressed: _isSharing ? null : _shareAudio,
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              AnimatedBuilder(
                animation: _glowController,
                builder: (_, __) => Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.effectColor.withOpacity(0.15),
                    boxShadow: _isPlaying
                        ? [
                            BoxShadow(
                              color: widget.effectColor.withOpacity(
                                0.3 + 0.3 * _glowController.value,
                              ),
                              blurRadius: 40,
                              spreadRadius: 10,
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Text(
                      widget.effectIcon,
                      style: const TextStyle(fontSize: 80),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              Text(
                widget.effectName,
                style: TextStyle(
                  color: widget.effectColor,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                _isPlaying ? "🔊 Playing..." : "Tap to preview",
                style: const TextStyle(color: Colors.white54, fontSize: 16),
              ),

              const SizedBox(height: 40),

              GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.effectColor,
                    boxShadow: [
                      BoxShadow(
                        color: widget.effectColor.withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 44,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: _isSaved ? null : _saveVoice,
                    icon: Icon(_isSaved ? Icons.check : Icons.save),
                    label: Text(
                      _isSaved ? "Saved!" : "Save Voice",
                      style: const TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isSaved
                          ? Colors.grey
                          : Colors.deepPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: _isSharing ? null : _shareAudio,
                    icon: _isSharing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.share),
                    label: Text(
                      _isSharing ? "Sharing..." : "Share Voice",
                      style: const TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.effectColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ── RECORD AGAIN ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.popUntil(context, (r) => r.isFirst),
                    icon: const Icon(Icons.mic),
                    label: const Text(
                      "Record Again",
                      style: TextStyle(fontSize: 16),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
