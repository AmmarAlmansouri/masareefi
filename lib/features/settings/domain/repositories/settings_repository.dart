/// Contract for app settings persistence (currency, theme).
abstract class SettingsRepository {
  Future<String?> getCurrencyCode();

  Future<String?> getThemeMode();

  Future<void> setCurrencyCode(String code);

  Future<void> setThemeMode(String mode);
}
