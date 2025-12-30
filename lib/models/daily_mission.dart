enum MissionType { viewCards, openPacks, collectCards }

class DailyMission {
  final String id;
  final String title;
  final String description;
  final MissionType type;
  final int progress;
  final int target;
  final int reward;
  final bool completed;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyMission({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    this.progress = 0,
    required this.target,
    required this.reward,
    this.completed = false,
    required this.expiresAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  double get progressPercentage => (progress / target).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'type': type.name,
        'progress': progress,
        'target': target,
        'reward': reward,
        'completed': completed,
        'expiresAt': expiresAt.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DailyMission.fromJson(Map<String, dynamic> json) => DailyMission(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        type: MissionType.values.firstWhere((e) => e.name == json['type']),
        progress: json['progress'] as int? ?? 0,
        target: json['target'] as int,
        reward: json['reward'] as int,
        completed: json['completed'] as bool? ?? false,
        expiresAt: DateTime.parse(json['expiresAt'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  DailyMission copyWith({
    String? id,
    String? title,
    String? description,
    MissionType? type,
    int? progress,
    int? target,
    int? reward,
    bool? completed,
    DateTime? expiresAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      DailyMission(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        type: type ?? this.type,
        progress: progress ?? this.progress,
        target: target ?? this.target,
        reward: reward ?? this.reward,
        completed: completed ?? this.completed,
        expiresAt: expiresAt ?? this.expiresAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
