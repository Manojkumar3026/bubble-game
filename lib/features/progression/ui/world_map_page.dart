import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/progression_bloc.dart';
import '../bloc/progression_state.dart';
import '../bloc/progression_event.dart';
import '../../game/data/level_registry.dart';
import '../../store/bloc/economy_bloc.dart';
import '../../store/bloc/economy_state.dart';
import '../../rewards/bloc/daily_rewards_bloc.dart';
import '../../rewards/bloc/daily_rewards_state.dart';
import '../../rewards/ui/daily_rewards_dialog.dart';
import '../../store/ui/booster_shop_dialog.dart';
import './widgets/challenges_dialog.dart';
import './leaderboard_page.dart';
import '../../settings/ui/settings_dialog.dart';

class WorldMapPage extends StatelessWidget {
  const WorldMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("WORLD MAP"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.shopping_bag, color: Colors.cyanAccent),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => const BoosterShopDialog(),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.blueGrey),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const SettingsDialog(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.leaderboard, color: Colors.amberAccent),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LeaderboardPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.assignment, color: Colors.orangeAccent),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const ChallengesDialog(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month, color: Colors.cyanAccent),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const DailyRewardsDialog(),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Row(
                children: [
                  BlocBuilder<EconomyBloc, EconomyState>(
                    builder: (context, state) {
                      return Row(
                        children: [
                          const Icon(
                            Icons.monetization_on,
                            color: Colors.amber,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            state.coins.toString(),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(width: 16),
                  BlocBuilder<ProgressionBloc, ProgressionState>(
                    builder: (context, state) {
                      if (state is ProgressionLoaded) {
                        final totalStars = state.levelStars.values.fold(
                          0,
                          (sum, v) => sum + v,
                        );
                        return Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              totalStars.toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<DailyRewardsBloc, DailyRewardsState>(
            listenWhen: (previous, current) =>
                current.canClaim && !previous.canClaim,
            listener: (context, state) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const DailyRewardsDialog(),
              );
            },
          ),
        ],
        child: BlocBuilder<ProgressionBloc, ProgressionState>(
          builder: (context, state) {
            if (state is ProgressionLoaded) {
              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: LevelRegistry.levels.length,
                itemBuilder: (context, index) {
                  final levelId = LevelRegistry.levels[index].id;
                  final isUnlocked = state.isUnlocked(levelId);
                  final stars = state.levelStars[levelId] ?? 0;

                  return _LevelNode(
                    levelId: levelId,
                    isUnlocked: isUnlocked,
                    stars: stars,
                    onTap: () {
                      if (isUnlocked) {
                        context.read<ProgressionBloc>().add(
                          SetCurrentLevel(levelId),
                        );
                        Navigator.pushNamed(context, '/game');
                      }
                    },
                  );
                },
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}

class _LevelNode extends StatelessWidget {
  final int levelId;
  final bool isUnlocked;
  final int stars;
  final VoidCallback onTap;

  const _LevelNode({
    required this.levelId,
    required this.isUnlocked,
    required this.stars,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: isUnlocked ? Colors.blueGrey.shade800 : Colors.black45,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnlocked
                ? Colors.cyanAccent.withValues(alpha: 0.5)
                : Colors.white12,
            width: 2,
          ),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: Colors.cyan.withValues(alpha: 0.1),
                    blurRadius: 10,
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: isUnlocked ? Colors.cyanAccent : Colors.grey,
              child: Text(
                levelId.toString(),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Level $levelId",
                    style: TextStyle(
                      color: isUnlocked ? Colors.white : Colors.white24,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (isUnlocked) _buildStars(),
                ],
              ),
            ),
            Icon(
              isUnlocked ? Icons.play_arrow : Icons.lock,
              color: isUnlocked ? Colors.cyanAccent : Colors.white24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStars() {
    return Row(
      children: List.generate(3, (index) {
        return Icon(
          Icons.star,
          size: 16,
          color: index < stars ? Colors.amber : Colors.white10,
        );
      }),
    );
  }
}
