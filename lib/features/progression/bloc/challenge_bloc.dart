import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/challenge.dart';
import '../../../shared/persistence/persistence_service.dart';
import '../../store/bloc/economy_bloc.dart';
import '../../store/bloc/economy_event.dart';

// --- Events ---
abstract class ChallengeEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadChallenges extends ChallengeEvent {}

class UpdateChallengeProgress extends ChallengeEvent {
  final ChallengeType type;
  final int increment;

  UpdateChallengeProgress(this.type, this.increment);

  @override
  List<Object?> get props => [type, increment];
}

class ClaimChallengeReward extends ChallengeEvent {
  final String challengeId;

  ClaimChallengeReward(this.challengeId);

  @override
  List<Object?> get props => [challengeId];
}

// --- State ---
class ChallengeState extends Equatable {
  final List<Challenge> challenges;
  final bool isLoading;

  const ChallengeState({this.challenges = const [], this.isLoading = false});

  @override
  List<Object?> get props => [challenges, isLoading];

  ChallengeState copyWith({List<Challenge>? challenges, bool? isLoading}) {
    return ChallengeState(
      challenges: challenges ?? this.challenges,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// --- Bloc ---
class ChallengeBloc extends Bloc<ChallengeEvent, ChallengeState> {
  final PersistenceService _persistence;
  final EconomyBloc _economyBloc;

  ChallengeBloc(this._persistence, this._economyBloc)
    : super(const ChallengeState()) {
    on<LoadChallenges>(_onLoadChallenges);
    on<UpdateChallengeProgress>(_onUpdateChallengeProgress);
    on<ClaimChallengeReward>(_onClaimChallengeReward);
  }

  void _onLoadChallenges(LoadChallenges event, Emitter<ChallengeState> emit) {
    emit(state.copyWith(isLoading: true));

    final challenges = [
      Challenge(
        id: 'pop_100',
        description: 'Pop 100 Bubbles',
        type: ChallengeType.popBubbles,
        targetValue: 100,
        currentValue: _persistence.getChallengeProgress('pop_100'),
        coinReward: 50,
        isClaimed: _persistence.isChallengeClaimed('pop_100'),
      ),
      Challenge(
        id: 'win_3',
        description: 'Win 3 Levels',
        type: ChallengeType.winLevels,
        targetValue: 3,
        currentValue: _persistence.getChallengeProgress('win_3'),
        coinReward: 100,
        isClaimed: _persistence.isChallengeClaimed('win_3'),
      ),
      Challenge(
        id: 'use_1_booster',
        description: 'Use 1 Booster',
        type: ChallengeType.useBoosters,
        targetValue: 1,
        currentValue: _persistence.getChallengeProgress('use_1_booster'),
        coinReward: 30,
        isClaimed: _persistence.isChallengeClaimed('use_1_booster'),
      ),
    ];

    emit(state.copyWith(challenges: challenges, isLoading: false));
  }

  void _onUpdateChallengeProgress(
    UpdateChallengeProgress event,
    Emitter<ChallengeState> emit,
  ) {
    final updatedChallenges = state.challenges.map((c) {
      if (c.type == event.type && !c.isClaimed) {
        final newValue = c.currentValue + event.increment;
        _persistence.saveChallengeProgress(c.id, newValue);
        return c.copyWith(currentValue: newValue);
      }
      return c;
    }).toList();

    emit(state.copyWith(challenges: updatedChallenges));
  }

  void _onClaimChallengeReward(
    ClaimChallengeReward event,
    Emitter<ChallengeState> emit,
  ) {
    final updatedChallenges = state.challenges.map((c) {
      if (c.id == event.challengeId && c.isCompleted && !c.isClaimed) {
        _persistence.markChallengeClaimed(c.id);
        _economyBloc.add(AddCoins(c.coinReward));
        return c.copyWith(isClaimed: true);
      }
      return c;
    }).toList();

    emit(state.copyWith(challenges: updatedChallenges));
  }
}
