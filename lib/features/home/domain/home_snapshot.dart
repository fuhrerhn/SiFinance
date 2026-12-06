import '../../budget/domain/budget.dart';
import '../../histori_transaksi/domain/history_transaction.dart';

/// Ringkasan yang ditampilkan di Beranda.
///
/// [income] dan [expense] adalah total transaksi bulan berjalan dalam rupiah
/// utuh (bukan sen), sama seperti nominal di [HistoryTransaction].
class HomeSnapshot {
  const HomeSnapshot({
    required this.income,
    required this.expense,
    required this.recentTransactions,
    required this.budgets,
  });

  final num income;
  final num expense;
  final List<HistoryTransaction> recentTransactions;
  final List<Budget> budgets;

  num get balance => income - expense;
}
