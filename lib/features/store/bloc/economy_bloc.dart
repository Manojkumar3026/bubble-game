import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../shared/persistence/persistence_service.dart';
import 'economy_event.dart';
import 'economy_state.dart';

class EconomyBloc extends Bloc<EconomyEvent, EconomyState> {
  final PersistenceService _persistence;

  EconomyBloc(this._persistence) : super(EconomyState.initial()) {
    on<LoadEconomy>(_onLoadEconomy);
    on<AddCoins>(_onAddCoins);
    on<AddBooster>(_onAddBooster);
    on<UseBooster>(_onUseBooster);
  }

  void _onLoadEconomy(LoadEconomy event, Emitter<EconomyState> emit) {
    final coins = _persistence.getCoins();
    final Map<String, int> boosters = {
      'bomb': _persistence.getBoosterCount('bomb'),
      'fire': _persistence.getBoosterCount('fire'),
      'rainbow': _persistence.getBoosterCount('rainbow'),
    };

    emit(EconomyState(coins: coins, boosters: boosters));
  }

  Future<void> _onAddCoins(AddCoins event, Emitter<EconomyState> emit) async {
    final newCoins = state.coins + event.amount;
    await _persistence.saveCoins(newCoins);
    emit(state.copyWith(coins: newCoins));
  }

  Future<void> _onAddBooster(
    AddBooster event,
    Emitter<EconomyState> emit,
  ) async {
    final currentCount = state.boosters[event.boosterId] ?? 0;
    final newCount = currentCount + event.count;
    await _persistence.saveBoosterCount(event.boosterId, newCount);

    final newBoosters = Map<String, int>.from(state.boosters);
    newBoosters[event.boosterId] = newCount;
    emit(state.copyWith(boosters: newBoosters));
  }

  Future<void> _onUseBooster(
    UseBooster event,
    Emitter<EconomyState> emit,
  ) async {
    final currentCount = state.boosters[event.boosterId] ?? 0;
    if (currentCount > 0) {
      final newCount = currentCount - 1;
      await _persistence.saveBoosterCount(event.boosterId, newCount);

      final newBoosters = Map<String, int>.from(state.boosters);
      newBoosters[event.boosterId] = newCount;
      emit(state.copyWith(boosters: newBoosters));
    }
  }
}
