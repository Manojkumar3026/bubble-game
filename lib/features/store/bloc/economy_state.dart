import 'package:equatable/equatable.dart';

class EconomyState extends Equatable {
  final int coins;
  final Map<String, int> boosters;

  const EconomyState({required this.coins, required this.boosters});

  factory EconomyState.initial() => const EconomyState(
    coins: 0,
    boosters: {'bomb': 0, 'fire': 0, 'rainbow': 0},
  );

  EconomyState copyWith({int? coins, Map<String, int>? boosters}) {
    return EconomyState(
      coins: coins ?? this.coins,
      boosters: boosters ?? this.boosters,
    );
  }

  @override
  List<Object?> get props => [coins, boosters];
}
