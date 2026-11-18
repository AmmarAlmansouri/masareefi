import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masareefi/core/constants/app_constants.dart';
import 'package:masareefi/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:masareefi/features/settings/presentation/cubit/settings_state.dart';

/// Currency selection + theme mode (system / light / dark).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _sectionTitle(context, 'العملة'),
              Card(
                child: Column(
                  children: [
                    for (final currency in Currency.all)
                      RadioListTile<String>(
                        value: currency.code,
                        groupValue: state.currencyCode,
                        onChanged: (code) {
                          if (code != null) {
                            context.read<SettingsCubit>().setCurrency(code);
                          }
                        },
                        title: Text(
                          '${currency.nameAr} (${currency.code})',
                        ),
                        subtitle: Text(currency.symbol),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle(context, 'المظهر'),
              Card(
                child: Column(
                  children: [
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.system,
                      groupValue: state.themeMode,
                      onChanged: (mode) {
                        if (mode != null) {
                          context.read<SettingsCubit>().setThemeMode(mode);
                        }
                      },
                      title: const Text('تلقائي (حسب النظام)'),
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.light,
                      groupValue: state.themeMode,
                      onChanged: (mode) {
                        if (mode != null) {
                          context.read<SettingsCubit>().setThemeMode(mode);
                        }
                      },
                      title: const Text('فاتح'),
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.dark,
                      groupValue: state.themeMode,
                      onChanged: (mode) {
                        if (mode != null) {
                          context.read<SettingsCubit>().setThemeMode(mode);
                        }
                      },
                      title: const Text('داكن'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
