import 'package:flutter/material.dart';

class VoiceEffect {
  final String name;
  final String icon;
  final Color color;
  final String frequency;
  final double speed; // ✅ replaces ffmpegFilter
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

// ✅ Updated effects list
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
