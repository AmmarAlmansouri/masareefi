import 'package:equatable/equatable.dart';

/// Immutable filter for the reports section: an inclusive date range plus an
/// optional set of categories (empty means "all categories").
class ReportFilter extends Equatable {
  final DateTime from;

  /// Inclusive end of the range.
  final DateTime to;

  /// Selected category ids. Empty set means "all categories".
  final Set<int> categoryIds;

  const ReportFilter({
    required this.from,
    required this.to,
    this.categoryIds = const {},
  });

  /// Defaults to the current calendar month.
  factory ReportFilter.currentMonth() {
    final now = DateTime.now();
    return ReportFilter(
      from: DateTime(now.year, now.month, 1),
      to: DateTime(now.year, now.month + 1, 0),
    );
  }

  bool get hasCategoryFilter => categoryIds.isNotEmpty;

  bool includesCategory(int id) =>
      categoryIds.isEmpty || categoryIds.contains(id);

  ReportFilter copyWith({
    DateTime? from,
    DateTime? to,
    Set<int>? categoryIds,
  }) {
    return ReportFilter(
      from: from ?? this.from,
      to: to ?? this.to,
      categoryIds: categoryIds ?? this.categoryIds,
    );
  }

  @override
  List<Object?> get props => [from, to, categoryIds];
}
