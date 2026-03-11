import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/economy_bloc.dart';
import '../bloc/economy_event.dart';
import '../bloc/economy_state.dart';

class BoosterShopDialog extends StatelessWidget {
  const BoosterShopDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EconomyBloc, EconomyState>(
      builder: (context, state) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF16213E),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.cyanAccent, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shopping_cart, color: Colors.cyanAccent),
                    SizedBox(width: 8),
                    Text(
                      "BOOSTER SHOP",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildBoosterItem(
                  context,
                  state,
                  "bomb",
                  "BOMB",
                  "Explodes nearby bubbles",
                  100,
                ),
                const SizedBox(height: 12),
                _buildBoosterItem(
                  context,
                  state,
                  "fire",
                  "FIRE",
                  "Burns through a line",
                  150,
                ),
                const SizedBox(height: 12),
                _buildBoosterItem(
                  context,
                  state,
                  "rainbow",
                  "RAINBOW",
                  "Matches any color",
                  200,
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "CLOSE",
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBoosterItem(
    BuildContext context,
    EconomyState state,
    String id,
    String name,
    String desc,
    int price,
  ) {
    final canAfford = state.coins >= price;
    final ownedCount = state.boosters[id] ?? 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _getBoosterIcon(id),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  desc,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
                Text(
                  "Owned: $ownedCount",
                  style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: canAfford
                ? () {
                    context.read<EconomyBloc>().add(AddCoins(-price));
                    context.read<EconomyBloc>().add(AddBooster(id, 1));
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyanAccent,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.monetization_on, size: 14),
                const SizedBox(width: 4),
                Text(price.toString()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _getBoosterIcon(String id) {
    switch (id) {
      case "bomb":
        return const Icon(Icons.wb_iridescent, color: Colors.orange);
      case "fire":
        return const Icon(Icons.local_fire_department, color: Colors.redAccent);
      case "rainbow":
        return const Icon(Icons.looks, color: Colors.purpleAccent);
      default:
        return const Icon(Icons.bolt, color: Colors.yellow);
    }
  }
}
