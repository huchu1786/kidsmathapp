import 'dart:convert';

class UserProfile {
  String name;
  String avatar;
  int totalScore;
  List<String> badges;

  UserProfile({
    required this.name,
    required this.avatar,
    this.totalScore = 0,
    this.badges = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'avatar': avatar,
      'totalScore': totalScore,
      'badges': badges,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] ?? '',
      avatar: map['avatar'] ?? '🦁',
      totalScore: map['totalScore']?.toInt() ?? 0,
      badges: List<String>.from(map['badges'] ?? []),
    );
  }

  String toJson() => json.encode(toMap());

  factory UserProfile.fromJson(String source) => UserProfile.fromMap(json.decode(source));
}
