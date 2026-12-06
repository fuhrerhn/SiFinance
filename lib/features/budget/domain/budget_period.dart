class BudgetDateRange {
  const BudgetDateRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  bool contains(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return !day.isBefore(start) && !day.isAfter(end);
  }
}

/// Nilai [dbValue] harus sama dengan isi kolom `budget.period_type`.
enum BudgetPeriod {
  weekly(dbValue: 'weekly', label: 'Setiap Minggu'),
  monthly(dbValue: 'monthly', label: 'Setiap Bulan'),
  yearly(dbValue: 'yearly', label: 'Setiap Tahun');

  const BudgetPeriod({required this.dbValue, required this.label});

  final String dbValue;
  final String label;

  static BudgetPeriod fromDb(String? value) => values.firstWhere(
    (period) => period.dbValue == value,
    orElse: () => BudgetPeriod.monthly,
  );

  /// Rentang tanggal periode yang memuat [date].
  /// Minggu dihitung Senin sampai Minggu.
  BudgetDateRange rangeFor(DateTime date) {
    switch (this) {
      case BudgetPeriod.weekly:
        {
          final start = DateTime(
            date.year,
            date.month,
            date.day - (date.weekday - 1),
          );
          return BudgetDateRange(
            start,
            DateTime(start.year, start.month, start.day + 6),
          );
        }
      case BudgetPeriod.monthly:
        return BudgetDateRange(
          DateTime(date.year, date.month, 1),
          DateTime(date.year, date.month + 1, 0),
        );
      case BudgetPeriod.yearly:
        return BudgetDateRange(
          DateTime(date.year, 1, 1),
          DateTime(date.year, 12, 31),
        );
    }
  }
}
