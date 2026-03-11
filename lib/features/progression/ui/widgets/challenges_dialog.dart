import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/challenge_bloc.dart';
import '../../models/challenge.dart';

class ChallengesDialog extends StatelessWidget {
  const ChallengesDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChallengeBloc, ChallengeState>(
      builder: (context, state) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF16213E),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.orangeAccent, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.assignment, color: Colors.orangeAccent),
                    SizedBox(width: 8),
                    Text(
                      "DAILY CHALLENGES",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (state.isLoading)
                  const CircularProgressIndicator()
                else
                  ...state.challenges.map(
                    (c) => _buildChallengeItem(context, c),
                  ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "CLOSE",
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChallengeItem(BuildContext context, Challenge challenge) {
    final progress = (challenge.currentValue / challenge.targetValue).clamp(
      0.0,
      1.0,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                challenge.description,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (challenge.isClaimed)
                const Icon(Icons.check_circle, color: Colors.green, size: 20)
              else if (challenge.isCompleted)
                ElevatedButton(
                  onPressed: () {
                    context.read<ChallengeBloc>().add(
                      ClaimChallengeReward(challenge.id),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orangeAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 0,
                    ),
                    minimumSize: const Size(60, 30),
                  ),
                  child: Text(
                    "CLAIM ${challenge.coinReward} 🪙",
                    style: const TextStyle(fontSize: 10),
                  ),
                )
              else
                Text(
                  "${challenge.currentValue}/${challenge.targetValue}",
                  style: const TextStyle(
                    color: Colors.orangeAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(
                challenge.isCompleted ? Colors.green : Colors.orangeAccent,
              ),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
