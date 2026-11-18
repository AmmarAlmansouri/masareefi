import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

class SettingsState extends Equatable {
  final String currencyCode;
  final ThemeMode themeMode;
  final bool loaded;

  const SettingsState({
    this.currencyCode = AppConstants.defaultCurrencyCode,
    this.themeMode = ThemeMode.system,
    this.loaded = false,
  });

  Currency get currency => Currency.fromCode(currencyCode);

  SettingsState copyWith({
    String? currencyCode,
    ThemeMode? themeMode,
    bool? loaded,
  }) {
    return SettingsState(
      currencyCode: currencyCode ?? this.currencyCode,
      themeMode: themeMode ?? this.themeMode,
      loaded: loaded ?? this.loaded,
    );
  }

  @override
  List<Object?> get props => [currencyCode, themeMode, loaded];
}
