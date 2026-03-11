import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../shared/persistence/persistence_service.dart';
import 'progression_event.dart';
import 'progression_state.dart';

class ProgressionBloc extends Bloc<ProgressionEvent, ProgressionState> {
  final PersistenceService _persistence;

  ProgressionBloc(this._persistence) : super(ProgressionInitial()) {
    on<LoadProgression>(_onLoadProgression);
    on<CompleteLevel>(_onCompleteLevel);
    on<SetCurrentLevel>(_onSetCurrentLevel);
  }

  void _onLoadProgression(
    LoadProgression event,
    Emitter<ProgressionState> emit,
  ) {
    // Collect progress for first 100 potential levels (or dynamic)
    final Map<int, int> progress = {};
    for (int i = 1; i <= 100; i++) {
      final stars = _persistence.getLevelStars(i);
      if (stars > 0) {
        progress[i] = stars;
      } else if (i > 1 && _persistence.getLevelStars(i - 1) == 0) {
        // Optimization: stop scanning if we hit a locked level gap
        // (Assuming sequential unlocking)
        break;
      }
    }

    emit(
      ProgressionLoaded(
        levelStars: progress,
        currentLevelId: 1, // Default to level 1
      ),
    );
  }

  Future<void> _onCompleteLevel(
    CompleteLevel event,
    Emitter<ProgressionState> emit,
  ) async {
    if (state is ProgressionLoaded) {
      final currentState = state as ProgressionLoaded;

      await _persistence.saveLevelStars(event.levelId, event.stars);
      await _persistence.saveHighScore(event.levelId, event.score);

      final Map<int, int> newProgress = Map.from(currentState.levelStars);
      if ((newProgress[event.levelId] ?? 0) < event.stars) {
        newProgress[event.levelId] = event.stars;
      }

      emit(
        ProgressionLoaded(
          levelStars: newProgress,
          currentLevelId: currentState.currentLevelId,
        ),
      );
    }
  }

  void _onSetCurrentLevel(
    SetCurrentLevel event,
    Emitter<ProgressionState> emit,
  ) {
    if (state is ProgressionLoaded) {
      final currentState = state as ProgressionLoaded;
      emit(
        ProgressionLoaded(
          levelStars: currentState.levelStars,
          currentLevelId: event.levelId,
        ),
      );
    }
  }
}
