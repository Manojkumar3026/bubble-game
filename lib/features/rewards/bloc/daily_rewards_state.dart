import 'package:equatable/equatable.dart';

class DailyRewardsState extends Equatable {
  final bool canClaim;
  final int consecutiveDays;
  final DateTime? lastClaimed;

  const DailyRewardsState({
    required this.canClaim,
    required this.consecutiveDays,
    this.lastClaimed,
  });

  factory DailyRewardsState.initial() =>
      const DailyRewardsState(canClaim: false, consecutiveDays: 0);

  DailyRewardsState copyWith({
    bool? canClaim,
    int? consecutiveDays,
    DateTime? lastClaimed,
  }) {
    return DailyRewardsState(
      canClaim: canClaim ?? this.canClaim,
      consecutiveDays: consecutiveDays ?? this.consecutiveDays,
      lastClaimed: lastClaimed ?? this.lastClaimed,
    );
  }

  @override
  List<Object?> get props => [canClaim, consecutiveDays, lastClaimed];
}
