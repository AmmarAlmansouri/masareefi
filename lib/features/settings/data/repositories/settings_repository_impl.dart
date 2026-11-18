import 'package:masareefi/core/constants/app_constants.dart';
import 'package:masareefi/core/database/app_database.dart';

import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final AppDatabase _database;

  SettingsRepositoryImpl(this._database);

  @override
  Future<String?> getCurrencyCode() =>
      _database.getSetting(AppConstants.settingCurrency);

  @override
  Future<String?> getThemeMode() =>
      _database.getSetting(AppConstants.settingThemeMode);

  @override
  Future<void> setCurrencyCode(String code) =>
      _database.setSetting(AppConstants.settingCurrency, code);

  @override
  Future<void> setThemeMode(String mode) =>
      _database.setSetting(AppConstants.settingThemeMode, mode);
}
