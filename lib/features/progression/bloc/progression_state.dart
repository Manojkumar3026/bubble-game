import 'package:equatable/equatable.dart';

abstract class ProgressionState extends Equatable {
  const ProgressionState();

  @override
  List<Object?> get props => [];
}

class ProgressionInitial extends ProgressionState {}

class ProgressionLoaded extends ProgressionState {
  final Map<int, int> levelStars; // LevelId -> StarCount
  final int currentLevelId;

  const ProgressionLoaded({
    required this.levelStars,
    required this.currentLevelId,
  });

  bool isUnlocked(int levelId) {
    if (levelId == 1) return true;
    return (levelStars[levelId - 1] ?? 0) > 0;
  }

  @override
  List<Object?> get props => [levelStars, currentLevelId];
}
