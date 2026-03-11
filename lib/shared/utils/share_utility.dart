import 'package:flutter/material.dart';

class ShareUtility {
  static void shareScore({
    required BuildContext context,
    required int score,
    required int level,
    required int stars,
  }) {
    // In a real app, use share_plus package:
    // Share.share(message);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Score shared! (Mock: $score pts)"),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
