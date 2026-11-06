import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/database/app_database.dart';
import 'core/theme/app_theme.dart';
import 'features/expense/data/datasources/expense_local_datasource.dart';
import 'features/expense/data/repositories/expense_repository_impl.dart';
import 'features/expense/presentation/cubit/expense_cubit.dart';
import 'features/expense/presentation/screens/home_screen.dart';
import 'features/settings/data/repositories/settings_repository_impl.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/settings/presentation/cubit/settings_state.dart';

/// Root widget: wires up dependency injection, localization (RTL Arabic),
/// theming (Material 3 + dark/light) and the Bloc providers.
class MasareefiApp extends StatelessWidget {
  final AppDatabase database;

  const MasareefiApp({super.key, required this.database});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>(
          create: (_) =>
              SettingsCubit(SettingsRepositoryImpl(database))..load(),
        ),
        BlocProvider<ExpenseCubit>(
          create: (_) => ExpenseCubit(
            ExpenseRepositoryImpl(ExpenseLocalDataSource(database)),
          ),
        ),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return MaterialApp(
            title: 'مصاريفي',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: state.themeMode,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
