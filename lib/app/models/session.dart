class Session {
  Session({
    required this.id,
    required this.goalId,
    required this.startAt,
    required this.endAt,
    required this.durationSeconds,
    required this.dateKey,
  });

  final String id;
  final String goalId;
  final DateTime startAt;
  final DateTime endAt;
  final int durationSeconds;

  /// YYYY-MM-DD (local)
  final String dateKey;

  Map<String, dynamic> toJson() => {
    'id': id,
    'goalId': goalId,
    'startAt': startAt.toIso8601String(),
    'endAt': endAt.toIso8601String(),
    'durationSeconds': durationSeconds,
    'dateKey': dateKey,
  };

  static Session fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'] as String,
      goalId: json['goalId'] as String,
      startAt: DateTime.parse(json['startAt'] as String),
      endAt: DateTime.parse(json['endAt'] as String),
      durationSeconds: json['durationSeconds'] as int,
      dateKey: json['dateKey'] as String,
    );
  }
}
