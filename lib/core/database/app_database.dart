import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:masareefi/core/constants/app_constants.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Stores a [DateTime] as epoch milliseconds so local wall-clock year/month/day
/// are preserved — essential for correct monthly grouping.
class DateConverter extends TypeConverter<DateTime, int> {
  const DateConverter();

  @override
  DateTime fromSql(int fromDb) => DateTime.fromMillisecondsSinceEpoch(fromDb);

  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}

/// Pre-defined + custom expense categories.
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// Material icon code point.
  IntColumn get icon => integer()();

  /// ARGB color value (Color.value).
  IntColumn get color => integer()();

  BoolColumn get isDefault => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// An individual expense transaction.
class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get amount => real()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  TextColumn get note => text().nullable()();
  IntColumn get date => integer().map(const DateConverter())();
  IntColumn get createdAt => integer().map(const DateConverter())();
}

/// Key/value store for app settings (currency, theme mode).
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Categories, Expenses, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultCategories();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  // ---------------------------------------------------------------------------
  // Expenses
  // ---------------------------------------------------------------------------

  Stream<List<Expense>> watchAllExpenses() => (select(expenses)
        ..orderBy([
          (t) => OrderingTerm.desc(t.date),
          (t) => OrderingTerm.desc(t.id),
        ]))
      .watch();

  Future<int> insertExpense(ExpensesCompanion entry) =>
      into(expenses).insert(entry);

  Future<void> updateExpense(ExpensesCompanion entry, int id) =>
      (update(expenses)..where((t) => t.id.equals(id))).write(entry);

  Future<void> deleteExpense(int id) =>
      (delete(expenses)..where((t) => t.id.equals(id))).go();

  Future<int> countExpensesForCategory(int categoryId) async {
    final rows = await (select(expenses)
          ..where((t) => t.categoryId.equals(categoryId)))
        .get();
    return rows.length;
  }

  // ---------------------------------------------------------------------------
  // Categories
  // ---------------------------------------------------------------------------

  Stream<List<Category>> watchAllCategories() => (select(categories)
        ..orderBy([
          (t) => OrderingTerm.asc(t.sortOrder),
          (t) => OrderingTerm.asc(t.id),
        ]))
      .watch();

  Future<Category?> getCategory(int id) =>
      (select(categories)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertCategory(CategoriesCompanion entry) =>
      into(categories).insert(entry);

  Future<void> updateCategory(CategoriesCompanion entry, int id) =>
      (update(categories)..where((t) => t.id.equals(id))).write(entry);

  Future<void> deleteCategory(int id) =>
      (delete(categories)..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  Stream<List<AppSetting>> watchSettings() => select(appSettings).watch();

  Future<String?> getSetting(String key) async {
    final row = await (select(appSettings)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) =>
      into(appSettings).insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: key, value: value));

  // ---------------------------------------------------------------------------
  // Seeding
  // ---------------------------------------------------------------------------

  Future<void> _seedDefaultCategories() async {
    await batch((batch) {
      batch.insertAll(
        categories,
        AppConstants.defaultCategories.map(
          (s) => CategoriesCompanion.insert(
            name: s.name,
            icon: s.icon.codePoint,
            color: s.color.value,
            sortOrder: Value(s.sortOrder),
          ),
        ),
      );
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'masareefi.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
