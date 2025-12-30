class User {
  final String id;
  final String username;
  final int coins;
  final int packs;
  final DateTime? lastLoginDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.username,
    this.coins = 0,
    this.packs = 3,
    this.lastLoginDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'coins': coins,
        'packs': packs,
        'lastLoginDate': lastLoginDate?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        username: json['username'] as String,
        coins: json['coins'] as int? ?? 0,
        packs: json['packs'] as int? ?? 3,
        lastLoginDate: json['lastLoginDate'] != null
            ? DateTime.parse(json['lastLoginDate'] as String)
            : null,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  User copyWith({
    String? id,
    String? username,
    int? coins,
    int? packs,
    DateTime? lastLoginDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      User(
        id: id ?? this.id,
        username: username ?? this.username,
        coins: coins ?? this.coins,
        packs: packs ?? this.packs,
        lastLoginDate: lastLoginDate ?? this.lastLoginDate,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
