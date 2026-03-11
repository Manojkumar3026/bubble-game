import 'package:equatable/equatable.dart';

class LeaderboardEntry extends Equatable {
  final String playerName;
  final int score;
  final int level;
  final DateTime date;

  const LeaderboardEntry({
    required this.playerName,
    required this.score,
    required this.level,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'playerName': playerName,
    'score': score,
    'level': level,
    'date': date.toIso8601String(),
  };

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      LeaderboardEntry(
        playerName: json['playerName'],
        score: json['score'],
        level: json['level'],
        date: DateTime.parse(json['date']),
      );

  @override
  List<Object?> get props => [playerName, score, level, date];
}
