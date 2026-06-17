class SavedVoice {
  final String id;
  final String name;
  final String path;
  final String category; // 'recording' or 'effect'
  final String effectName;
  final String effectIcon;
  final DateTime savedAt;
  final double speed;
  final double pitch;
  bool isFavorite;

  SavedVoice({
    required this.id,
    required this.name,
    required this.path,
    required this.category,
    required this.effectName,
    required this.effectIcon,
    required this.savedAt,
    required this.speed,
    required this.pitch,
    this.isFavorite = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'path': path,
    'category': category,
    'effectName': effectName,
    'effectIcon': effectIcon,
    "speed": speed,
    "pitch": pitch,
    'savedAt': savedAt.toIso8601String(),
    'isFavorite': isFavorite ? 1 : 0,
  };

  factory SavedVoice.fromMap(Map<String, dynamic> map) => SavedVoice(
    id: map['id'],
    name: map['name'],
    path: map['path'],
    category: map['category'],
    effectName: map['effectName'],
    effectIcon: map['effectIcon'],
    savedAt: DateTime.parse(map['savedAt']),
    speed: (map['speed'] ?? 1.0).toDouble(),
    pitch: (map['pitch'] ?? 1.0).toDouble(),
    isFavorite: map['isFavorite'] == 1,
  );
}
