import 'package:equatable/equatable.dart';

enum ChallengeType { popBubbles, winLevels, useBoosters, reachScore }

class Challenge extends Equatable {
  final String id;
  final String description;
  final ChallengeType type;
  final int targetValue;
  final int currentValue;
  final int coinReward;
  final bool isClaimed;

  const Challenge({
    required this.id,
    required this.description,
    required this.type,
    required this.targetValue,
    this.currentValue = 0,
    required this.coinReward,
    this.isClaimed = false,
  });

  bool get isCompleted => currentValue >= targetValue;

  Challenge copyWith({int? currentValue, bool? isClaimed}) {
    return Challenge(
      id: id,
      description: description,
      type: type,
      targetValue: targetValue,
      currentValue: currentValue ?? this.currentValue,
      coinReward: coinReward,
      isClaimed: isClaimed ?? this.isClaimed,
    );
  }

  @override
  List<Object?> get props => [id, currentValue, isClaimed];
}
