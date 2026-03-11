import 'package:equatable/equatable.dart';

abstract class ProgressionEvent extends Equatable {
  const ProgressionEvent();

  @override
  List<Object?> get props => [];
}

class LoadProgression extends ProgressionEvent {}

class CompleteLevel extends ProgressionEvent {
  final int levelId;
  final int stars;
  final int score;

  const CompleteLevel({
    required this.levelId,
    required this.stars,
    required this.score,
  });

  @override
  List<Object?> get props => [levelId, stars, score];
}

class SetCurrentLevel extends ProgressionEvent {
  final int levelId;

  const SetCurrentLevel(this.levelId);

  @override
  List<Object?> get props => [levelId];
}
