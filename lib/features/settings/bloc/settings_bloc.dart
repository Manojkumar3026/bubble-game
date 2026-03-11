import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../shared/persistence/persistence_service.dart';
import '../../../shared/audio/audio_manager.dart';
import '../../../shared/services/haptic_service.dart';

// Events
abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class ToggleSound extends SettingsEvent {}

class ToggleMusic extends SettingsEvent {}

class ToggleHaptics extends SettingsEvent {}

class LoadSettings extends SettingsEvent {}

// State
class SettingsState extends Equatable {
  final bool soundEnabled;
  final bool musicEnabled;
  final bool hapticsEnabled;

  const SettingsState({
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.hapticsEnabled = true,
  });

  SettingsState copyWith({
    bool? soundEnabled,
    bool? musicEnabled,
    bool? hapticsEnabled,
  }) {
    return SettingsState(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }

  @override
  List<Object?> get props => [soundEnabled, musicEnabled, hapticsEnabled];
}

// Bloc
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final PersistenceService _persistence;

  SettingsBloc(this._persistence) : super(const SettingsState()) {
    on<LoadSettings>(_onLoadSettings);
    on<ToggleSound>(_onToggleSound);
    on<ToggleMusic>(_onToggleMusic);
    on<ToggleHaptics>(_onToggleHaptics);
  }

  void _onLoadSettings(LoadSettings event, Emitter<SettingsState> emit) {
    final sound = _persistence.isSoundEnabled();
    final music = _persistence.isMusicEnabled();
    final haptics = _persistence.isHapticsEnabled();

    AudioManager.instance.setSfxEnabled(sound);
    AudioManager.instance.setMusicEnabled(music);
    HapticService.instance.updateSettings(haptics);

    emit(
      state.copyWith(
        soundEnabled: sound,
        musicEnabled: music,
        hapticsEnabled: haptics,
      ),
    );
  }

  Future<void> _onToggleSound(
    ToggleSound event,
    Emitter<SettingsState> emit,
  ) async {
    final newValue = !state.soundEnabled;
    await _persistence.setSoundEnabled(newValue);
    AudioManager.instance.setSfxEnabled(newValue);
    emit(state.copyWith(soundEnabled: newValue));
  }

  Future<void> _onToggleMusic(
    ToggleMusic event,
    Emitter<SettingsState> emit,
  ) async {
    final newValue = !state.musicEnabled;
    await _persistence.setMusicEnabled(newValue);
    AudioManager.instance.setMusicEnabled(newValue);
    emit(state.copyWith(musicEnabled: newValue));
  }

  Future<void> _onToggleHaptics(
    ToggleHaptics event,
    Emitter<SettingsState> emit,
  ) async {
    final newValue = !state.hapticsEnabled;
    await _persistence.setHapticsEnabled(newValue);
    HapticService.instance.updateSettings(newValue);
    emit(state.copyWith(hapticsEnabled: newValue));
  }
}
