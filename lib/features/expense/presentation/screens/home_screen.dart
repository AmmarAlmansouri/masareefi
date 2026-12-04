import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masareefi/features/expense/domain/entities/expense.dart';
import 'package:masareefi/features/expense/domain/entities/month_period.dart';
import 'package:masareefi/features/expense/domain/entities/monthly_summary.dart';
import 'package:masareefi/features/expense/presentation/cubit/expense_cubit.dart';
import 'package:masareefi/features/expense/presentation/cubit/expense_state.dart';
import 'package:masareefi/features/settings/presentation/cubit/settings_cubit.dart';

import 'package:masareefi/features/settings/presentation/screens/settings_screen.dart';

import 'add_edit_expense_screen.dart';
import 'categories_screen.dart';
import 'report_screen.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_list_tile.dart';
import '../widgets/expense_pie_chart.dart';
import '../widgets/month_header.dart';
import '../widgets/summary_cards.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Align(
          alignment: Alignment.centerRight,
          child: Text('مصاريفي'),
        ),
        actions: [
          IconButton(
            tooltip: 'التقارير',
            icon: const Icon(Icons.assessment_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportScreen()),
            ),
          ),
          IconButton(
            tooltip: 'الفئات',
            icon: const Icon(Icons.category_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CategoriesScreen()),
            ),
          ),
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditExpenseScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة مصروف'),
      ),
      body: BlocConsumer<ExpenseCubit, ExpenseState>(
        listener: (context, state) {
          final index = state.months.indexOf(state.selectedMonth);
          if (index >= 0 &&
              _pageController.hasClients &&
              (_pageController.page?.round() ?? 0) != index) {
            _pageController.jumpToPage(index);
          }
        },
        builder: (context, state) {
          if (state.status == ExpenseStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == ExpenseStatus.failure) {
            return EmptyState(
              icon: Icons.error_rounded,
              title: 'حدث خطأ',
              subtitle: state.error ?? 'تعذر تحميل البيانات',
            );
          }

          final currencyCode =
              context.watch<SettingsCubit>().state.currencyCode;
          final months = state.months;
          final selectedIndex =
              months.indexOf(state.selectedMonth).clamp(0, months.length - 1);

          return Column(
            children: [
              MonthHeader(
                month: state.selectedMonth,
                canGoNewer: selectedIndex > 0,
                canGoOlder: selectedIndex < months.length - 1,
                onNewer: () => context.read<ExpenseCubit>().goToNextMonth(),
                onOlder: () => context.read<ExpenseCubit>().goToPreviousMonth(),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  // In RTL the first page (current month) sits on the left and
                  // older months extend to the right, so the right arrow (>) to
                  // the previous month and the left arrow (<) to the next month
                  // match the standard RTL navigation flow.
                  reverse: true,
                  itemCount: months.length,
                  onPageChanged: (index) {
                    if (index >= 0 && index < months.length) {
                      context.read<ExpenseCubit>().selectMonth(months[index]);
                    }
                  },
                  itemBuilder: (context, index) {
                    final month = months[index];
                    return _MonthDashboard(
                      month: month,
                      summary: state.summaries[month] ?? MonthlySummary.empty,
                      expenses: state.expensesByMonth[month] ?? const [],
                      state: state,
                      currencyCode: currencyCode,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MonthDashboard extends StatelessWidget {
  final MonthPeriod month;
  final MonthlySummary summary;
  final List<Expense> expenses;
  final ExpenseState state;
  final String currencyCode;

  const _MonthDashboard({
    required this.month,
    required this.summary,
    required this.expenses,
    required this.state,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        SummaryCards(summary: summary, currencyCode: currencyCode),
        const SizedBox(height: 16),
        ExpensePieChart(
          summary: summary,
          categories: state.categories,
          currencyCode: currencyCode,
        ),
        const SizedBox(height: 24),
        Text(
          'المعاملات',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (expenses.isEmpty)
          const EmptyState(
            icon: Icons.savings_rounded,
            title: 'لا توجد مصروفات',
            subtitle: 'اضغط على زر الإضافة لتسجيل أول مصروف',
          )
        else
          for (final expense in expenses)
            ExpenseListTile(
              expense: expense,
              category: state.categoryById(expense.categoryId),
              currencyCode: currencyCode,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditExpenseScreen(expense: expense),
                ),
              ),
              onDelete: () => _deleteWithConfirm(context, expense),
              onConfirmDismiss: () => _confirmDelete(context, expense),
              onDismissed: () => _deleteExpense(context, expense),
            ),
      ],
    );
  }

  Future<bool> _confirmDelete(BuildContext context, Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المصروف'),
        content: const Text('هل أنت متأكد من حذف هذا المصروف؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    return confirmed ?? false;
  }

  Future<void> _deleteExpense(BuildContext context, Expense expense) async {
    if (expense.id == null || !context.mounted) return;
    await context.read<ExpenseCubit>().deleteExpense(expense.id!);
  }

  Future<void> _deleteWithConfirm(BuildContext context, Expense expense) async {
    if (await _confirmDelete(context, expense) && context.mounted) {
      await _deleteExpense(context, expense);
    }
  }
}
