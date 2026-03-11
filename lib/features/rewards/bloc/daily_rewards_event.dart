import 'package:equatable/equatable.dart';

abstract class DailyRewardsEvent extends Equatable {
  const DailyRewardsEvent();

  @override
  List<Object?> get props => [];
}

class CheckDailyReward extends DailyRewardsEvent {}

class ClaimDailyReward extends DailyRewardsEvent {
  final int rewardCoins;
  const ClaimDailyReward(this.rewardCoins);

  @override
  List<Object?> get props => [rewardCoins];
}
