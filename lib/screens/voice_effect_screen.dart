import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'apply_effect_screen.dart';

class VoiceEffect {
  final String name;
  final String icon;
  final Color color;
  final String frequency;
  final double speed;
  final double pitch;

  const VoiceEffect({
    required this.name,
    required this.icon,
    required this.color,
    required this.frequency,
    required this.speed,
    required this.pitch,
  });
}

final List<VoiceEffect> voiceEffects = [
  VoiceEffect(
    name: "Robot",
    icon: "🤖",
    color: Colors.blueGrey,
    frequency: "440 Hz",
    speed: 1.0,
    pitch: 0.5,
  ),
  VoiceEffect(
    name: "Helium",
    icon: "🎈",
    color: Colors.pink,
    frequency: "800 Hz",
    speed: 1.5,
    pitch: 2.0,
  ),
  VoiceEffect(
    name: "Giant",
    icon: "👹",
    color: Colors.green,
    frequency: "120 Hz",
    speed: 0.7,
    pitch: 0.3,
  ),
  VoiceEffect(
    name: "Android",
    icon: "🦾",
    color: Colors.teal,
    frequency: "350 Hz",
    speed: 1.2,
    pitch: 0.8,
  ),
  VoiceEffect(
    name: "Drunk",
    icon: "🍺",
    color: Colors.amber,
    frequency: "200 Hz",
    speed: 0.8,
    pitch: 0.7,
  ),
  VoiceEffect(
    name: "Cave",
    icon: "🏔️",
    color: Colors.brown,
    frequency: "250 Hz",
    speed: 0.9,
    pitch: 0.6,
  ),
  VoiceEffect(
    name: "Echo",
    icon: "🔁",
    color: Colors.indigo,
    frequency: "300 Hz",
    speed: 1.0,
    pitch: 1.0,
  ),
  VoiceEffect(
    name: "Radio",
    icon: "📻",
    color: Colors.orange,
    frequency: "1.2 kHz",
    speed: 1.1,
    pitch: 1.2,
  ),
  VoiceEffect(
    name: "Chipmunk",
    icon: "🐿️",
    color: Colors.yellow,
    frequency: "900 Hz",
    speed: 1.8,
    pitch: 2.5,
  ),
  VoiceEffect(
    name: "Demon",
    icon: "😈",
    color: Colors.red,
    frequency: "80 Hz",
    speed: 0.5,
    pitch: 0.2,
  ),
  VoiceEffect(
    name: "Alien",
    icon: "👽",
    color: Colors.lightGreen,
    frequency: "600 Hz",
    speed: 1.3,
    pitch: 1.8,
  ),
  VoiceEffect(
    name: "Whisper",
    icon: "🤫",
    color: Colors.purple,
    frequency: "150 Hz",
    speed: 0.9,
    pitch: 1.5,
  ),
  VoiceEffect(
    name: "Deep",
    icon: "🎙️",
    color: Colors.deepPurple,
    frequency: "100 Hz",
    speed: 0.6,
    pitch: 0.4,
  ),
  VoiceEffect(
    name: "Chorus",
    icon: "🎵",
    color: Colors.cyan,
    frequency: "520 Hz",
    speed: 1.0,
    pitch: 1.3,
  ),
  VoiceEffect(
    name: "Vintage",
    icon: "📺",
    color: Colors.lime,
    frequency: "400 Hz",
    speed: 0.95,
    pitch: 0.9,
  ),
  VoiceEffect(
    name: "Telephone",
    icon: "☎️",
    color: Colors.grey,
    frequency: "2.4 kHz",
    speed: 1.1,
    pitch: 1.4,
  ),
];

class VoiceEffectsScreen extends StatefulWidget {
  final String recordedPath;
  const VoiceEffectsScreen({super.key, required this.recordedPath});

  @override
  State<VoiceEffectsScreen> createState() => _VoiceEffectsScreenState();
}

class _VoiceEffectsScreenState extends State<VoiceEffectsScreen> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  int? _selectedIndex;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player.pause();
      setState(() => _isPlaying = false);
    } else {
      await _player.setFilePath(widget.recordedPath);
      await _player.play();
      setState(() => _isPlaying = true);
      _player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          if (mounted) setState(() => _isPlaying = false);
        }
      });
    }
  }

  Future<void> _applyEffect() async {
    if (_selectedIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a voice effect first")),
      );
      return;
    }

    final effect = voiceEffects[_selectedIndex!];

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ApplyEffectScreen(
            effectPath: widget.recordedPath,
            effectName: effect.name,
            effectIcon: effect.icon,
            effectColor: effect.color,
            speed: effect.speed,
            pitch: effect.pitch,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        foregroundColor: Colors.white,
        title: const Text("Voice Effects"),
        elevation: 0,
      ),

      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.mic, color: Colors.deepPurpleAccent, size: 32),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Original Recording",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        "Tap to preview",
                        style: TextStyle(color: Colors.white54),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  backgroundColor: Colors.deepPurple,
                  child: IconButton(
                    icon: Icon(
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                    ),
                    onPressed: _togglePlay,
                  ),
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Select Voice Effect",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: voiceEffects.length,
              itemBuilder: (context, index) {
                final effect = voiceEffects[index];
                final isSelected = _selectedIndex == index;

                return GestureDetector(
                  onTap: () => setState(() => _selectedIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? effect.color.withOpacity(0.3)
                          : Colors.white10,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? effect.color : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(effect.icon, style: const TextStyle(fontSize: 36)),
                        const SizedBox(height: 8),
                        Text(
                          effect.name,
                          style: TextStyle(
                            color: isSelected ? effect.color : Colors.white70,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          effect.frequency,
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 50),
            child: SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed: _applyEffect,
                icon: const Icon(Icons.auto_fix_high),
                label: const Text(
                  "Apply Effect",
                  style: TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
