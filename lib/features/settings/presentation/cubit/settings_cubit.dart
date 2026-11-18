import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/settings_repository.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository _repository;

  SettingsCubit(this._repository) : super(const SettingsState());

  Future<void> load() async {
    try {
      final currency = await _repository.getCurrencyCode();
      final theme = await _repository.getThemeMode();
      emit(state.copyWith(
        currencyCode: currency ?? state.currencyCode,
        themeMode: _parseThemeMode(theme),
        loaded: true,
      ));
    } catch (_) {
      emit(state.copyWith(loaded: true));
    }
  }

  Future<void> setCurrency(String code) async {
    emit(state.copyWith(currencyCode: code));
    await _repository.setCurrencyCode(code);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _repository.setThemeMode(mode.name);
  }

  ThemeMode _parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
