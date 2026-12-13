import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/sign_in_page.dart';
import '../../budget/data/budget_repository.dart';
import '../../budget/domain/budget.dart';
import '../../budget/presentation/budget_format.dart' as budget_format;
import '../../budget/presentation/budget_page.dart';
import '../../chat/data/chat_service.dart';
import '../../chat/presentation/chat_fab.dart';
import '../../chat/presentation/chat_page.dart';
import '../../dashboard/data/dashboard_repository.dart';
import '../../dashboard/presentation/dashboard_page.dart';
import '../../histori_transaksi/data/histori_transaksi_repository.dart';
import '../../histori_transaksi/domain/history_transaction.dart';
import '../../histori_transaksi/presentation/histori_transaksi_page.dart';
import '../../histori_transaksi/presentation/widgets/history_transaction_tile.dart';
import '../../manual_logging/data/manual_logging_repository.dart';
import '../../manual_logging/presentation/manual_logging_page.dart';
import '../../voice_logging/data/voice_logging_service.dart';
import '../demo_finance.dart';
import '../domain/home_snapshot.dart';
import 'home_controller.dart';

final _rupiahDecimal = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp',
  decimalDigits: 2,
);

/// Nominal ringkasan dengan dua angka di belakang koma, seperti desain.
String _formatRupiahDecimal(num value) => _rupiahDecimal.format(value);

const _namaHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
const _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// "Minggu 17 Mei 2026" tanpa bergantung pada data locale intl.
String _formatTanggalPanjang(DateTime date) =>
    '${_namaHari[date.weekday - 1]} ${date.day} '
    '${_namaBulan[date.month - 1]} ${date.year}';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.chatService,
    this.userEmail,
    this.dashboardRepository,
    this.budgetRepository,
    this.historiTransaksiRepository,
    this.manualLoggingRepository,
    this.voiceLogging,
    this.onSignOut,
  });

  final ChatService? chatService;
  final String? userEmail;
  final DashboardRepository? dashboardRepository;
  final BudgetRepository? budgetRepository;
  final HistoriTransaksiRepository? historiTransaksiRepository;
  final ManualLoggingRepository? manualLoggingRepository;
  final VoiceLoggingService? voiceLogging;
  final Future<void> Function()? onSignOut;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final _demo = DemoFinance();
  late final _chatService = widget.chatService ?? createChatService();
  late final HomeController _homeController;
  final _openedTabs = <int>{0};
  int _selectedNavIndex = 0;
  int _transactionRevision = 0;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    _homeController = _createHomeController()..reload();
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.historiTransaksiRepository !=
            widget.historiTransaksiRepository ||
        oldWidget.budgetRepository != widget.budgetRepository) {
      _homeController.dispose();
      _homeController = _createHomeController()..reload();
    }
  }

  @override
  void dispose() {
    _homeController.dispose();
    super.dispose();
  }

  HomeController _createHomeController() => HomeController(
    widget.historiTransaksiRepository ?? _demo.historyTransactions,
    widget.budgetRepository ?? _demo.budgets,
  );

  /// Dipanggil setelah transaksi disimpan supaya semua tab ikut segar.
  void _onTransactionSaved() {
    if (!mounted) return;
    setState(() => _transactionRevision++);
    _homeController.reload();
  }

  void _onNavTapped(int index) {
    FocusScope.of(context).unfocus();
    if (index == 2) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ManualLoggingPage(
            repository: widget.manualLoggingRepository ?? _demo,
            onOpenAiChat: _openAiChat,
            onSaved: _onTransactionSaved,
          ),
        ),
      );
      return;
    }
    setState(() {
      _selectedNavIndex = index;
      _openedTabs.add(index);
    });
  }

  /// Dibuka di atas Beranda atau Manual Logging, jadi tombol kembali balik ke
  /// layar asal.
  void _openAiChat() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (chatContext) => ChatPage(
          service: _chatService,
          voiceLogging: widget.voiceLogging,
          onTransactionSaved: _onTransactionSaved,
          onBack: () => Navigator.of(chatContext).pop(),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    if (_signingOut) return;
    final signOut = widget.onSignOut;
    if (signOut != null) {
      setState(() => _signingOut = true);
      try {
        await signOut();
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal keluar. Coba lagi.')),
          );
        }
      } finally {
        if (mounted) setState(() => _signingOut = false);
      }
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SignInPage(chatService: widget.chatService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedNavIndex,
        children: [
          _buildHome(),
          if (_openedTabs.contains(1))
            DashboardPage(
              repository: widget.dashboardRepository ?? _demo,
              transactionRevision: _transactionRevision,
              onSignOut: _signingOut ? null : _logout,
            )
          else
            const SizedBox.shrink(),
          const SizedBox.shrink(),
          if (_openedTabs.contains(3))
            BudgetPage(
              repository: widget.budgetRepository ?? _demo.budgets,
              transactionRevision: _transactionRevision,
              onBack: () => _onNavTapped(0),
            )
          else
            const SizedBox.shrink(),
          if (_openedTabs.contains(4))
            HistoriTransaksiPage(
              repository:
                  widget.historiTransaksiRepository ??
                  _demo.historyTransactions,
              transactionRevision: _transactionRevision,
            )
          else
            const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom == 0
          ? _buildBottomNavigationBar()
          : null,
    );
  }

  Widget _buildHome() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        floatingActionButton: ChatFab(onPressed: _openAiChat),
        body: Stack(
          children: [
            // Top Blue Background Header
            Container(
              height: 180,
              width: double.infinity,
              decoration: const BoxDecoration(color: Color(0xFF0038BC)),
            ),
            SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: ChatFab.clearance),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Bar (Profile, Greeting, Notifications, Logout)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          // Profile Avatar
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              color: Color(0xFF0038BC),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Greeting
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Hai Kamu!',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Sudah siap kelola keuangan hari ini?',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Notification Bell Button
                          InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Tidak ada notifikasi baru'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.notifications_none_rounded,
                                color: Color(0xFF0038BC),
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Logout Button
                          InkWell(
                            onTap: _logout,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.logout_rounded,
                                color: Color(0xFF0038BC),
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    _buildSummarySection(),
                    if (widget.onSignOut != null) ...[
                      const SizedBox(height: 16),
                      Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.dashboard_outlined),
                              title: const Text('Dashboard Personal'),
                              subtitle: const Text(
                                'Lihat ringkasan pengeluaran',
                              ),
                              onTap: () => _onNavTapped(1),
                            ),
                            ListTile(
                              leading: const Icon(
                                Icons.account_balance_wallet_outlined,
                              ),
                              title: const Text('Kelola Budget'),
                              subtitle: const Text(
                                'Atur batas pengeluaran per kategori',
                              ),
                              onTap: () => _onNavTapped(3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Ringkasan nyata dari repository, diperbarui setiap transaksi disimpan.
  Widget _buildSummarySection() {
    return ListenableBuilder(
      listenable: _homeController,
      builder: (context, _) {
        final snapshot = _homeController.snapshot;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.onSignOut == null) _buildDemoNotice(),
            if (snapshot != null) ...[
              _buildBalanceCard(snapshot),
              const SizedBox(height: 16),
              _buildBudgetCard(snapshot.budgets),
              const SizedBox(height: 16),
              _buildRecentTransactionsCard(snapshot.recentTransactions),
            ] else if (_homeController.failed)
              _buildSummaryMessage(
                'Ringkasan gagal dimuat. Periksa koneksi lalu coba lagi.',
                actionLabel: 'Coba lagi',
                onAction: _homeController.reload,
              )
            else
              _buildSummaryMessage('Memuat ringkasan keuangan...'),
          ],
        );
      },
    );
  }

  /// Mode demo menyimpan transaksi hanya di memori. Beri tahu pengguna
  /// supaya tidak mengira transaksi sudah masuk ke tabel Supabase.
  Widget _buildDemoNotice() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0x33FFFFFF),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Mode demo: transaksi hanya tersimpan selama sesi ini dan '
                'tidak dikirim ke Supabase. Jalankan aplikasi dengan '
                'konfigurasi Supabase untuk menyimpan ke server.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  height: 1.35,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryMessage(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: Color(0xFF475467),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 4),
              TextButton(onPressed: onAction, child: Text(actionLabel)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(HomeSnapshot snapshot) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF0035B3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sisa Keuangan',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatRupiahDecimal(snapshot.balance),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildAmountBox(
                    label: 'Pemasukan',
                    amount: snapshot.income,
                    icon: Icons.arrow_downward_rounded,
                    color: const Color(0xFF00A843),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildAmountBox(
                    label: 'Pengeluaran',
                    amount: snapshot.expense,
                    icon: Icons.arrow_upward_rounded,
                    color: const Color(0xFFFF1E40),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountBox({
    required String label,
    required num amount,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: Icon(icon, color: color, size: 13),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  _formatRupiahDecimal(amount),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(List<Budget> budgets) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Budget Saya',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF101828),
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Pantau pengeluaran budget anda',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Color(0xFF475467),
              ),
            ),
            const SizedBox(height: 18),
            if (budgets.isEmpty)
              const Text(
                'Belum ada budget. Tambah lewat menu Budget di bawah.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: Color(0xFF667085),
                ),
              )
            else
              for (final (index, budget) in budgets.take(3).indexed) ...[
                if (index > 0)
                  const Divider(height: 24, color: Color(0xFFF2F4F7)),
                _buildBudgetRow(budget),
              ],
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetRow(Budget budget) {
    final remaining = budget.remainingMinorUnits;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                budget.category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF101828),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              budget_format.formatRupiah(budget.limitMinorUnits),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF101828),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Terpakai ${budget_format.formatRupiah(budget.spentMinorUnits)}',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: Color(0xFF98A2B3),
              ),
            ),
            Text(
              'dari ${budget_format.formatRupiah(budget.limitMinorUnits)}',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: Color(0xFF98A2B3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: budget.fraction,
            minHeight: 8,
            backgroundColor: const Color(0xFFE5E7EB),
            valueColor: AlwaysStoppedAnimation<Color>(
              budget.isOverBudget
                  ? const Color(0xFFFF1E40)
                  : const Color(0xFF004CFF),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${budget.percent}% terpakai',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: budget.isOverBudget
                    ? const Color(0xFFFF1E40)
                    : const Color(0xFF475467),
              ),
            ),
            Text(
              remaining >= 0
                  ? 'Sisa ${budget_format.formatRupiah(remaining)}'
                  : 'Lebih ${budget_format.formatRupiah(-remaining)}',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFF00A843),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentTransactionsCard(List<HistoryTransaction> transactions) {
    final latestDate = transactions.isEmpty ? null : transactions.first.date;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Transaksi Terakhir',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF101828),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              latestDate == null
                  ? 'Belum ada transaksi'
                  : _formatTanggalPanjang(latestDate),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Color(0xFF98A2B3),
              ),
            ),
            const SizedBox(height: 12),
            if (transactions.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Catat transaksi pertamamu lewat tombol + di bawah.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Color(0xFF667085),
                  ),
                ),
              )
            else
              for (final (index, transaction)
                  in transactions.take(3).indexed) ...[
                if (index > 0)
                  const Divider(height: 24, color: Color(0xFFF2F4F7)),
                _buildRecentTransactionRow(transaction),
              ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTransactionRow(HistoryTransaction transaction) {
    final description = transaction.description?.trim() ?? '';
    final location = transaction.location?.trim() ?? '';
    final subtitle = description.isNotEmpty
        ? description
        : location.isNotEmpty
        ? location
        : transaction.paymentAccount ?? '';
    final sign = transaction.isExpense ? '-' : '+';
    return Row(
      children: [
        HistoryCategoryIcon(
          iconName: transaction.iconName,
          colorHex: transaction.colorHex,
          size: 38,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transaction.categoryName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF101828),
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF667085),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$sign${rupiahDenganSpasi(transaction.amount)}',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: transaction.isExpense
                ? const Color(0xFF101828)
                : const Color(0xFF00A843),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              // 1. Beranda
              Expanded(
                child: _buildNavItem(
                  index: 0,
                  imageAsset: 'assets/icons/ic_beranda.png',
                  label: 'Beranda',
                ),
              ),
              // 2. Dashboard
              Expanded(
                child: _buildNavItem(
                  index: 1,
                  imageAsset: 'assets/icons/ic_dashboard.png',
                  label: 'Dashboard',
                ),
              ),
              // 3. Catat (Center FAB Button)
              Expanded(
                child: GestureDetector(
                  onTap: () => _onNavTapped(2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFF004CFF),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x33004CFF),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Catat',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF98A2B3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 4. Budget
              Expanded(
                child: _buildNavItem(
                  index: 3,
                  imageAsset: 'assets/icons/ic_budget.png',
                  label: 'Budget',
                ),
              ),
              // 5. Transaksi
              Expanded(
                child: _buildNavItem(
                  index: 4,
                  icon: Icons.receipt_long_outlined,
                  label: 'Transaksi',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    IconData? icon,
    String? imageAsset,
    required String label,
  }) {
    final isSelected = _selectedNavIndex == index;
    final color = isSelected
        ? const Color(0xFF004CFF)
        : const Color(0xFF98A2B3);

    return InkWell(
      onTap: () => _onNavTapped(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imageAsset != null)
              Image.asset(
                imageAsset,
                width: 22,
                height: 22,
                fit: BoxFit.contain,
                color: color,
              )
            else
              Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
