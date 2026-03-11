import 'package:flutter/services.dart';

class HapticService {
  static final HapticService instance = HapticService._();
  HapticService._();

  bool _enabled = true;

  void updateSettings(bool enabled) {
    _enabled = enabled;
  }

  void lightImpact() {
    if (!_enabled) return;
    HapticFeedback.lightImpact();
  }

  void mediumImpact() {
    if (!_enabled) return;
    HapticFeedback.mediumImpact();
  }

  void heavyImpact() {
    if (!_enabled) return;
    HapticFeedback.heavyImpact();
  }

  void selectionClick() {
    if (!_enabled) return;
    HapticFeedback.selectionClick();
  }

  void vibrate() {
    if (!_enabled) return;
    HapticFeedback.vibrate();
  }
}
