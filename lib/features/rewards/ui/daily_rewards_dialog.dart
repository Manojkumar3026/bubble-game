import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/daily_rewards_bloc.dart';
import '../bloc/daily_rewards_event.dart';
import '../bloc/daily_rewards_state.dart';
import '../../store/bloc/economy_bloc.dart';
import '../../store/bloc/economy_event.dart';

class DailyRewardsDialog extends StatelessWidget {
  const DailyRewardsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DailyRewardsBloc, DailyRewardsState>(
      builder: (context, state) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.amberAccent, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.card_giftcard,
                  color: Colors.amberAccent,
                  size: 60,
                ),
                const SizedBox(height: 16),
                const Text(
                  "DAILY REWARD",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Day ${state.consecutiveDays + 1} of 7",
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 24),
                _buildRewardGrid(state.consecutiveDays),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: state.canClaim
                      ? () {
                          final reward = _getRewardForDay(
                            state.consecutiveDays,
                          );
                          context.read<DailyRewardsBloc>().add(
                            ClaimDailyReward(reward),
                          );
                          context.read<EconomyBloc>().add(AddCoins(reward));
                          Navigator.pop(context);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amberAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    state.canClaim ? "CLAIM" : "ALREADY CLAIMED",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRewardGrid(int currentDay) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: List.generate(7, (index) {
        final isToday = index == currentDay;
        final isClaimed = index < currentDay;

        return Container(
          width: 60,
          height: 80,
          decoration: BoxDecoration(
            color: isToday
                ? Colors.amberAccent.withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isToday
                  ? Colors.amberAccent
                  : (isClaimed ? Colors.green : Colors.white10),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "${index + 1}",
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
              const Icon(Icons.monetization_on, color: Colors.amber, size: 20),
              Text(
                "${_getRewardForDay(index)}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isClaimed)
                const Icon(Icons.check_circle, color: Colors.green, size: 14),
            ],
          ),
        );
      }),
    );
  }

  int _getRewardForDay(int day) {
    final rewards = [50, 100, 150, 200, 250, 300, 1000];
    return rewards[day % 7];
  }
}
