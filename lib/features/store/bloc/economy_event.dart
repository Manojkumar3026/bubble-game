import 'package:equatable/equatable.dart';

abstract class EconomyEvent extends Equatable {
  const EconomyEvent();

  @override
  List<Object?> get props => [];
}

class LoadEconomy extends EconomyEvent {}

class AddCoins extends EconomyEvent {
  final int amount;
  const AddCoins(this.amount);
  @override
  List<Object?> get props => [amount];
}

class AddBooster extends EconomyEvent {
  final String boosterId;
  final int count;
  const AddBooster(this.boosterId, this.count);
  @override
  List<Object?> get props => [boosterId, count];
}

class UseBooster extends EconomyEvent {
  final String boosterId;
  const UseBooster(this.boosterId);
  @override
  List<Object?> get props => [boosterId];
}
