import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../shared/persistence/persistence_service.dart';
import 'daily_rewards_event.dart';
import 'daily_rewards_state.dart';

class DailyRewardsBloc extends Bloc<DailyRewardsEvent, DailyRewardsState> {
  final PersistenceService _persistence;

  DailyRewardsBloc(this._persistence) : super(DailyRewardsState.initial()) {
    on<CheckDailyReward>(_onCheckDailyReward);
    on<ClaimDailyReward>(_onClaimDailyReward);
  }

  void _onCheckDailyReward(
    CheckDailyReward event,
    Emitter<DailyRewardsState> emit,
  ) {
    final lastClaimStr = _persistence.getLastClaimDate();
    if (lastClaimStr == null) {
      emit(state.copyWith(canClaim: true, consecutiveDays: 0));
      return;
    }

    final lastClaim = DateTime.parse(lastClaimStr);
    final now = DateTime.now();
    final difference = now.difference(lastClaim).inDays;

    if (difference >= 1) {
      // It's a new day!
      int newConsecutive = (state.consecutiveDays) % 7;
      if (difference > 1) {
        // Streak broken
        newConsecutive = 0;
      }
      emit(
        state.copyWith(
          canClaim: true,
          consecutiveDays: newConsecutive,
          lastClaimed: lastClaim,
        ),
      );
    } else {
      emit(
        state.copyWith(
          canClaim: false,
          consecutiveDays: state.consecutiveDays,
          lastClaimed: lastClaim,
        ),
      );
    }
  }

  Future<void> _onClaimDailyReward(
    ClaimDailyReward event,
    Emitter<DailyRewardsState> emit,
  ) async {
    final now = DateTime.now();
    await _persistence.saveLastClaimDate(now.toIso8601String());

    emit(
      state.copyWith(
        canClaim: false,
        consecutiveDays: (state.consecutiveDays + 1) % 7,
        lastClaimed: now,
      ),
    );
  }
}
