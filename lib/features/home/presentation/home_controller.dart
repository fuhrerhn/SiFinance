import 'package:flutter/foundation.dart';

import '../../budget/data/budget_repository.dart';
import '../../budget/domain/budget.dart';
import '../../histori_transaksi/data/histori_transaksi_repository.dart';
import '../../histori_transaksi/domain/history_filter.dart';
import '../../histori_transaksi/domain/history_transaction.dart';
import '../domain/home_snapshot.dart';

/// Memuat data nyata untuk Beranda: pemasukan/pengeluaran bulan ini,
/// transaksi terbaru, dan ringkasan budget.
///
/// Data diambil dari repository yang sama dengan halaman Transaksi dan Budget,
/// jadi Beranda selalu mencerminkan transaksi yang baru disimpan.
class HomeController extends ChangeNotifier {
  HomeController(
    this._historyRepository,
    this._budgetRepository, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Jumlah transaksi per permintaan saat menjumlahkan bulan berjalan.
  static const _monthPageSize = 200;

  /// Jumlah transaksi terbaru yang ditampilkan di kartu "Transaksi Terakhir".
  static const recentLimit = 5;

  final HistoriTransaksiRepository _historyRepository;
  final BudgetRepository _budgetRepository;
  final DateTime Function() _clock;

  HomeSnapshot? _snapshot;
  bool _loading = true;
  bool _failed = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  HomeSnapshot? get snapshot => _snapshot;
  bool get loading => _loading;
  bool get failed => _failed;

  /// Memuat ulang seluruh data Beranda.
  Future<void> reload() async {
    _loading = true;
    _failed = false;
    _notify();
    try {
      final now = _clock();
      final filter = HistoryFilter(
        start: DateTime(now.year, now.month),
        end: DateTime(now.year, now.month + 1, 0),
      );

      // Tiga permintaan berjalan bersamaan supaya Beranda tidak terasa lambat.
      // Future.wait menunggu semuanya, jadi kegagalan salah satu request
      // tidak meninggalkan error yang tidak tertangani.
      final results = await Future.wait<Object>([
        _loadAll(filter),
        _historyRepository.load(
          HistoryFilter.none,
          offset: 0,
          limit: recentLimit,
        ),
        _budgetRepository.loadBudgets(),
      ]);
      final monthTransactions = results[0] as List<HistoryTransaction>;
      final recent = results[1] as List<HistoryTransaction>;
      final budgets = results[2] as List<Budget>;

      num income = 0;
      num expense = 0;
      for (final transaction in monthTransactions) {
        if (transaction.isExpense) {
          expense += transaction.amount;
        } else {
          income += transaction.amount;
        }
      }

      _snapshot = HomeSnapshot(
        income: income,
        expense: expense,
        recentTransactions: recent,
        budgets: budgets,
      );
    } catch (error, stack) {
      // Jangan sembunyikan kegagalan: tampilkan tombol coba lagi di Beranda.
      debugPrint('Gagal memuat ringkasan Beranda: $error\n$stack');
      _failed = true;
    }
    _loading = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<List<HistoryTransaction>> _loadAll(HistoryFilter filter) async {
    final transactions = <HistoryTransaction>[];
    while (true) {
      final page = await _historyRepository.load(
        filter,
        offset: transactions.length,
        limit: _monthPageSize,
      );
      transactions.addAll(page);
      if (page.length < _monthPageSize) return transactions;
    }
  }
}
