import 'package:animated_sidebar_menu/models/save_voice_model.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';

import '../services/voice_storage_service.dart';

class SavedVoicesScreen extends StatefulWidget {
  const SavedVoicesScreen({super.key});

  @override
  State<SavedVoicesScreen> createState() => _SavedVoicesScreenState();
}

class _SavedVoicesScreenState extends State<SavedVoicesScreen> {
  List<SavedVoice> _allVoices = [];
  List<SavedVoice> _filteredVoices = [];
  String _selectedCategory = 'all';
  String _searchQuery = '';
  String? _playingId;
  final AudioPlayer _player = AudioPlayer();
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _categories = [
    {'key': 'all', 'label': 'All'},
    {'key': 'recording', 'label': 'Recordings'},
    {'key': 'effect', 'label': 'Effects'},
    {'key': 'favorite', 'label': 'Favorites'},
  ];

  @override
  void initState() {
    super.initState();
    _loadVoices();
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (mounted) setState(() => _playingId = null);
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadVoices() async {
    final voices = await VoiceStorageService.getAllVoices();
    setState(() {
      _allVoices = voices;
      _applyFilter();
    });
  }

  void _applyFilter() {
    List<SavedVoice> result = _allVoices;

    if (_selectedCategory == 'favorite') {
      result = result.where((v) => v.isFavorite).toList();
    } else if (_selectedCategory != 'all') {
      result = result.where((v) => v.category == _selectedCategory).toList();
    }

    // Search filter
    if (_searchQuery.isNotEmpty) {
      result = result
          .where(
            (v) =>
                v.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                v.effectName.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }

    _filteredVoices = result;
  }

  Future<void> _togglePlay(SavedVoice voice) async {
    if (_playingId == voice.id) {
      await _player.pause();
      setState(() => _playingId = null);
    } else {
      await _player.setFilePath(voice.path);
      await _player.setSpeed(voice.speed);
      await _player.setPitch(voice.pitch);
      await _player.play();
      if (mounted) {
        setState(() => _playingId = voice.id);
      }
    }
  }

  Future<void> _deleteVoice(SavedVoice voice) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text(
          "Delete Voice",
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Delete "${voice.name}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    await VoiceStorageService.deleteVoice(voice.id);
    await _loadVoices();

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Voice deleted")));
    }
  }

  Future<void> _toggleFavorite(SavedVoice voice) async {
    await VoiceStorageService.toggleFavorite(voice.id);
    await _loadVoices();
  }

  Future<void> _renameVoice(SavedVoice voice) async {
    final controller = TextEditingController(text: voice.name);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text(
          "Rename Voice",
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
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
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            child: const Text("Rename", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await VoiceStorageService.renameVoice(voice.id, controller.text.trim());
    await _loadVoices();
  }

  void _shareVoice(SavedVoice voice) {
    Share.shareXFiles([XFile(voice.path)], subject: voice.name);
  }

  void _showMenu(BuildContext context, SavedVoice voice) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            Text(
              voice.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 16),

            _menuTile(
              icon: voice.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
              label: voice.isFavorite
                  ? "Remove from Favorites"
                  : "Add to Favorites",
              onTap: () {
                Navigator.pop(context);
                _toggleFavorite(voice);
              },
            ),
            _menuTile(
              icon: Icons.edit,
              color: Colors.blue,
              label: "Rename",
              onTap: () {
                Navigator.pop(context);
                _renameVoice(voice);
              },
            ),
            _menuTile(
              icon: Icons.share,
              color: Colors.green,
              label: "Share",
              onTap: () {
                Navigator.pop(context);
                _shareVoice(voice);
              },
            ),
            _menuTile(
              icon: Icons.delete,
              color: Colors.red,
              label: "Delete",
              onTap: () {
                Navigator.pop(context);
                _deleteVoice(voice);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.15),
        child: Icon(icon, color: color),
      ),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        foregroundColor: Colors.white,
        title: const Text("Saved Voices"),
        elevation: 0,
        centerTitle: true,
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                  _applyFilter();
                });
              },
              decoration: InputDecoration(
                hintText: "Search voices...",
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: Colors.white38),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white38),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _applyFilter();
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ── CATEGORY TABS ──
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategory == cat['key'];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = cat['key']!;
                      _applyFilter();
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.deepPurple : Colors.white10,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      cat['label']!,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white54,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // ── VOICE LIST ──
          Expanded(
            child: _filteredVoices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.mic_off,
                          color: Colors.white24,
                          size: 60,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isNotEmpty
                              ? "No voices found"
                              : "No saved voices yet",
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredVoices.length,
                    itemBuilder: (context, index) {
                      final voice = _filteredVoices[index];
                      final isPlaying = _playingId == voice.id;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isPlaying
                                ? Colors.deepPurpleAccent
                                : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Effect icon
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.deepPurple.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  voice.effectIcon.isNotEmpty
                                      ? voice.effectIcon
                                      : "🎙️",
                                  style: const TextStyle(fontSize: 26),
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Name & date
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          voice.name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (voice.isFavorite)
                                        const Icon(
                                          Icons.favorite,
                                          color: Colors.red,
                                          size: 16,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${voice.effectName} • ${_formatDate(voice.savedAt)}',
                                    style: const TextStyle(
                                      color: Colors.white38,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Play button
                            CircleAvatar(
                              backgroundColor: Colors.deepPurple,
                              radius: 20,
                              child: IconButton(
                                iconSize: 18,
                                icon: Icon(
                                  isPlaying ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                ),
                                onPressed: () => _togglePlay(voice),
                              ),
                            ),

                            const SizedBox(width: 8),

                            // Menu button
                            CircleAvatar(
                              backgroundColor: Colors.white10,
                              radius: 20,
                              child: IconButton(
                                iconSize: 18,
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Colors.white,
                                ),
                                onPressed: () => _showMenu(context, voice),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
