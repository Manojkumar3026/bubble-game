import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/leaderboard_entry.dart';
import '../../../shared/persistence/persistence_service.dart';

// --- Events ---
abstract class LeaderboardEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadLeaderboard extends LeaderboardEvent {}

class AddScoreToLeaderboard extends LeaderboardEvent {
  final int score;
  final int level;
  final String playerName;

  AddScoreToLeaderboard({
    required this.score,
    required this.level,
    this.playerName = 'Player',
  });

  @override
  List<Object?> get props => [score, level, playerName];
}

// --- State ---
class LeaderboardState extends Equatable {
  final List<LeaderboardEntry> entries;
  final bool isLoading;

  const LeaderboardState({this.entries = const [], this.isLoading = false});

  @override
  List<Object?> get props => [entries, isLoading];

  LeaderboardState copyWith({
    List<LeaderboardEntry>? entries,
    bool? isLoading,
  }) {
    return LeaderboardState(
      entries: entries ?? this.entries,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// --- Bloc ---
class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  final PersistenceService _persistence;

  LeaderboardBloc(this._persistence) : super(const LeaderboardState()) {
    on<LoadLeaderboard>(_onLoadLeaderboard);
    on<AddScoreToLeaderboard>(_onAddScoreToLeaderboard);
  }

  void _onLoadLeaderboard(
    LoadLeaderboard event,
    Emitter<LeaderboardState> emit,
  ) {
    emit(state.copyWith(isLoading: true));
    final entries = _persistence.getLeaderboard();
    entries.sort((a, b) => b.score.compareTo(a.score));
    emit(state.copyWith(entries: entries, isLoading: false));
  }

  void _onAddScoreToLeaderboard(
    AddScoreToLeaderboard event,
    Emitter<LeaderboardState> emit,
  ) {
    final newEntry = LeaderboardEntry(
      playerName: event.playerName,
      score: event.score,
      level: event.level,
      date: DateTime.now(),
    );

    final currentEntries = List<LeaderboardEntry>.from(state.entries);
    currentEntries.add(newEntry);
    currentEntries.sort((a, b) => b.score.compareTo(a.score));

    // Keep only top 50
    final topEntries = currentEntries.take(50).toList();

    _persistence.saveLeaderboard(topEntries);
    emit(state.copyWith(entries: topEntries));
  }
}
