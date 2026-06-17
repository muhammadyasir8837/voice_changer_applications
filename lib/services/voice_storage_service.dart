import 'dart:convert';
import 'package:animated_sidebar_menu/models/save_voice_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VoiceStorageService {
  static const String _key = 'saved_voices';

  // ✅ Save a voice
  static Future<void> saveVoice(SavedVoice voice) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getAllVoices();
    list.add(voice);
    final encoded = list.map((v) => jsonEncode(v.toMap())).toList();
    await prefs.setStringList(_key, encoded);
  }

  // ✅ Get all voices
  static Future<List<SavedVoice>> getAllVoices() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    return list.map((v) => SavedVoice.fromMap(jsonDecode(v))).toList();
  }

  // ✅ Delete a voice
  static Future<void> deleteVoice(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getAllVoices();
    list.removeWhere((v) => v.id == id);
    final encoded = list.map((v) => jsonEncode(v.toMap())).toList();
    await prefs.setStringList(_key, encoded);
  }

  // ✅ Toggle favorite
  static Future<void> toggleFavorite(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getAllVoices();
    final index = list.indexWhere((v) => v.id == id);
    if (index != -1) {
      list[index].isFavorite = !list[index].isFavorite;
    }
    final encoded = list.map((v) => jsonEncode(v.toMap())).toList();
    await prefs.setStringList(_key, encoded);
  }

  // ✅ Rename a voice
  static Future<void> renameVoice(String id, String newName) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getAllVoices();
    final index = list.indexWhere((v) => v.id == id);
    if (index != -1) {
      list[index] = SavedVoice(
        id: list[index].id,
        name: newName,
        path: list[index].path,
        category: list[index].category,
        effectName: list[index].effectName,
        effectIcon: list[index].effectIcon,
        savedAt: list[index].savedAt,
        speed: list[index].speed, // ✅ preserve speed
        pitch: list[index].pitch,
        isFavorite: list[index].isFavorite,
      );
    }
    final encoded = list.map((v) => jsonEncode(v.toMap())).toList();
    await prefs.setStringList(_key, encoded);
  }
}
