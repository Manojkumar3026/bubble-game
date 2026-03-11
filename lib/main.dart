import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/game/bubble_game.dart';
import 'features/game/ui/game_hud.dart';
import 'features/game/ui/game_menu_overlay.dart';
import 'features/game/ui/level_start_overlay.dart';
import 'features/game/data/level_registry.dart';

import 'package:expenset_racker/shared/persistence/persistence_service.dart';
import 'package:expenset_racker/features/progression/bloc/progression_bloc.dart';
import 'package:expenset_racker/features/progression/bloc/progression_event.dart';
import 'package:expenset_racker/features/progression/bloc/progression_state.dart';
import 'package:expenset_racker/features/progression/ui/world_map_page.dart';
import 'package:expenset_racker/features/monetization/ad_manager.dart';
import 'package:expenset_racker/features/store/bloc/economy_bloc.dart';
import 'package:expenset_racker/features/store/bloc/economy_event.dart';
import 'package:expenset_racker/features/rewards/bloc/daily_rewards_bloc.dart';
import 'package:expenset_racker/features/rewards/bloc/daily_rewards_event.dart';
import 'package:expenset_racker/shared/audio/audio_manager.dart';
import 'package:expenset_racker/features/progression/bloc/challenge_bloc.dart';
import 'package:expenset_racker/features/progression/bloc/leaderboard_bloc.dart';
import 'package:expenset_racker/features/settings/bloc/settings_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // SharedPreferences is critical for the BLoCs.
  final prefs = await SharedPreferences.getInstance();

  // Initialize these in the background so they don't block the UI startup.
  AdManager.instance.initialize();
  AudioManager.instance.initialize();

  final persistence = PersistenceService(prefs);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              ProgressionBloc(persistence)..add(LoadProgression()),
        ),
        BlocProvider(
          create: (context) => EconomyBloc(persistence)..add(LoadEconomy()),
        ),
        BlocProvider(
          create: (context) =>
              DailyRewardsBloc(persistence)..add(CheckDailyReward()),
        ),
        BlocProvider(
          create: (context) =>
              ChallengeBloc(persistence, context.read<EconomyBloc>())
                ..add(LoadChallenges()),
        ),
        BlocProvider(
          create: (context) =>
              LeaderboardBloc(persistence)..add(LoadLeaderboard()),
        ),
        BlocProvider(
          create: (context) => SettingsBloc(persistence)..add(LoadSettings()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bubble Shooter Pro',
      theme: ThemeData.dark(),
      initialRoute: '/',
      routes: {
        '/': (context) => const WorldMapPage(),
        '/game': (context) => const GamePage(),
      },
    );
  }
}

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    final progressionState = context.watch<ProgressionBloc>().state;
    final int levelId = (progressionState is ProgressionLoaded)
        ? progressionState.currentLevelId
        : 1;

    return Scaffold(
      body: GameWidget<BubbleGame>(
        game: BubbleGame(initialLevelId: levelId),
        overlayBuilderMap: {
          'HUD': (context, game) => GameHUD(game: game),
          'LevelStart': (context, game) => LevelStartOverlay(
            game: game,
            levelIndex: game.levelManager.currentLevelIndex,
          ),
          'SecondChance': (context, game) => GameMenuOverlay(
            game: game,
            title: "OUT OF SHOTS!",
            message: "Watch an ad for 5 extra shots?",
            actionLabel: "WATCH AD",
            onAction: () {
              AdManager.instance.showRewarded(
                (reward) {
                  game.levelManager.grantSecondChance();
                },
                () {
                  game.overlays.remove('SecondChance');
                },
              );
            },
          ),
          'GameOver': (context, game) => GameMenuOverlay(
            game: game,
            title: "GAME OVER",
            message: "You ran out of shots!",
            actionLabel: "RETRY",
            onAction: () {
              game.overlays.remove('GameOver');
              // Show interstitial 33% of the time on failure
              if (DateTime.now().millisecond % 3 == 0) {
                AdManager.instance.showInterstitial(() {
                  game.levelManager.loadLevel(
                    game.levelManager.currentLevelIndex,
                  );
                });
              } else {
                game.levelManager.loadLevel(
                  game.levelManager.currentLevelIndex,
                );
              }
            },
          ),
          'Victory': (context, game) {
            final stars = game.levelManager.calculateStars();
            context.read<ProgressionBloc>().add(
              CompleteLevel(
                levelId: game.levelManager.currentConfig.id,
                stars: stars,
                score: game.levelManager.score,
              ),
            );

            // Add coins for victory
            context.read<EconomyBloc>().add(AddCoins(stars * 10));

            return GameMenuOverlay(
              game: game,
              title: "VICTORY!",
              message:
                  "Level Complete! Score: ${game.levelManager.score}\nEarned ${stars * 10} Coins!",
              actionLabel: "NEXT LEVEL",
              isVictory: true,
              onAction: () {
                game.overlays.remove('Victory');
                // Always show interstitial on victory for monetization
                AdManager.instance.showInterstitial(() {
                  final nextLevelId = game.levelManager.currentLevelIndex + 2;
                  if (nextLevelId <= LevelRegistry.levels.length) {
                    context.read<ProgressionBloc>().add(
                      SetCurrentLevel(nextLevelId),
                    );
                    game.levelManager.loadLevel(
                      game.levelManager.currentLevelIndex + 1,
                    );
                  } else {
                    Navigator.pop(context);
                  }
                });
              },
            );
          },
        },
        initialActiveOverlays: const ['HUD'],
      ),
    );
  }
}
