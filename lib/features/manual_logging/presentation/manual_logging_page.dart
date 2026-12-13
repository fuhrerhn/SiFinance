import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../chat/presentation/chat_fab.dart';
import '../data/manual_logging_repository.dart';
import '../domain/manual_transaction.dart';
import 'manual_logging_controller.dart';
import 'widgets/amount_input.dart';
import 'widgets/design_styles.dart';
import 'widgets/logging_sheets.dart';
import 'widgets/option_chip.dart';

class ManualLoggingPage extends StatefulWidget {
  const ManualLoggingPage({
    super.key,
    required this.repository,
    this.onSaved,
    this.onOpenAiChat,
  });

  final ManualLoggingRepository repository;

  /// Dipanggil setiap kali transaksi berhasil tersimpan, misalnya untuk
  /// memuat ulang dashboard.
  final VoidCallback? onSaved;

  /// Dipanggil tombol "Catat Menggunakan AI" dan tombol chat mengambang untuk
  /// membuka halaman AI Chat.
  final VoidCallback? onOpenAiChat;

  @override
  State<ManualLoggingPage> createState() => _ManualLoggingPageState();
}

class _ManualLoggingPageState extends State<ManualLoggingPage> {
  late final _controller = ManualLoggingController(widget.repository)
    ..loadCategories();
  final _amountField = TextEditingController();
  final _locationField = TextEditingController();
  final _descriptionField = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _amountField.dispose();
    _locationField.dispose();
    _descriptionField.dispose();
    super.dispose();
  }

  void _comingSoon(String feature) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$feature segera hadir.')));
  }

  Future<void> _pickType() async {
    final picked = await showTypeSheet(context, _controller.type);
    if (picked != null) _controller.setType(picked);
  }

  Future<void> _pickDate() async {
    final picked = await showDateSheet(
      context,
      current: _controller.date,
      today: _controller.today,
    );
    if (picked != null) _controller.setDate(picked);
  }

  Future<void> _pickCategory() async {
    if (_controller.categoriesFailed) {
      await _controller.loadCategories();
      return;
    }
    final picked = await showCategorySheet(
      context,
      categories: _controller.categoriesForType,
      current: _controller.category,
      type: _controller.type,
    );
    if (picked != null) _controller.selectCategory(picked);
  }

  Future<void> _addAccount() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddAccountDialog(),
    );
    if (name != null) _controller.addAccount(name);
  }

  /// Menyimpan lalu menjalankan [afterSave] kalau berhasil.
  Future<void> _save(VoidCallback afterSave) async {
    FocusScope.of(context).unfocus();
    final saved = await _controller.save();
    if (!saved || !mounted) return;
    widget.onSaved?.call();
    afterSave();
  }

  void _finish() => Navigator.of(context).maybePop();

  void _addAnother() {
    _amountField.clear();
    _locationField.clear();
    _descriptionField.clear();
    _controller.resetForNext();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Transaksi tersimpan.')));
  }

  String _dateLabel() {
    final date = _controller.date;
    if (date == _controller.today) return 'Hari ini';
    return DateFormat('d MMM y', 'id_ID').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Disembunyikan saat keyboard terbuka supaya tidak menutupi kolom isian.
      floatingActionButton: switch (widget.onOpenAiChat) {
        final open? when MediaQuery.viewInsetsOf(context).bottom == 0 =>
          ChatFab(onPressed: open),
        _ => null,
      },
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => Column(
            children: [
              _Header(
                onBack: () => Navigator.of(context).maybePop(),
                onUpload: () => _comingSoon('Upload struk'),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Theme(
                        // Kolom isian setinggi 40 dengan garis tipis.
                        data: Theme.of(context).copyWith(
                          inputDecorationTheme: InputDecorationTheme(
                            isDense: true,
                            filled: true,
                            fillColor: fieldFill,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            hintStyle: const TextStyle(
                              fontSize: 12,
                              letterSpacing: 0,
                              color: textHint,
                            ),
                            enabledBorder: _fieldBorder(neutralLine),
                            focusedBorder: _fieldBorder(
                              Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        child: _buildForm(context),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: color),
  );

  Widget _buildForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          child: _buildOptions(),
        ),
        const SizedBox(height: 56),
        AmountInput(controller: _amountField, onChanged: _controller.setAmount),
        const SizedBox(height: 72),
        Container(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            widget.onOpenAiChat == null ? 24 : ChatFab.clearance,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Color(0x26000000),
                offset: Offset(0, -1),
                blurRadius: 3,
              ),
            ],
          ),
          child: _buildDetails(context),
        ),
      ],
    );
  }

  /// Pilihan tipe, tanggal, dan tombol AI di atas nominal.
  Widget _buildOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SelectorChip(
                label: _controller.type.label,
                icon: _controller.type == TransactionType.expense
                    ? 'arrow_up'
                    : 'arrow_down',
                onTap: _pickType,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SelectorChip(
                label: _dateLabel(),
                icon: 'calendar',
                onTap: _pickDate,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed:
              widget.onOpenAiChat ?? () => _comingSoon('Catat menggunakan AI'),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: textLight,
            minimumSize: const Size.fromHeight(32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            textStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 12),
          ),
          icon: const SizedBox.square(
            dimension: 16,
            child: Padding(
              padding: EdgeInsets.only(left: 2.7, top: 0.6),
              child: OverflowBox(
                alignment: Alignment.topLeft,
                child: FigmaIcon('mic_ai'),
              ),
            ),
          ),
          label: const Text('Catat Menggunakan AI'),
        ),
      ],
    );
  }

  /// Isi panel bawah: akun, kolom isian, dan tombol simpan.
  Widget _buildDetails(BuildContext context) {
    final category = _controller.category;
    const inputText = TextStyle(
      fontSize: 12,
      letterSpacing: 0,
      color: textDark,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final account in _controller.accounts)
              OptionChip(
                label: account,
                selected: _controller.account == account,
                onTap: () => _controller.selectAccount(account),
              ),
            OptionChip(
              label: 'Tambah Akun',
              icon: 'account_plus',
              onTap: _addAccount,
            ),
          ],
        ),
        const SizedBox(height: 18),
        _CategoryField(
          label: category?.name,
          loading: _controller.loadingCategories,
          failed: _controller.categoriesFailed,
          onTap: _pickCategory,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _locationField,
          onChanged: _controller.setLocation,
          style: inputText,
          decoration: const InputDecoration(
            hintText: 'Belinya dimana? (cth: pasar)',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _descriptionField,
          onChanged: _controller.setDescription,
          style: inputText,
          decoration: const InputDecoration(hintText: 'Beli apa (cth: sayur)'),
        ),
        const SizedBox(height: 12),
        _PersonalField(
          value: _controller.isPersonal,
          onChanged: _controller.setPersonal,
        ),
        if (_controller.error case final error?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 51),
        PrimaryButton(
          onPressed: _controller.saving ? null : () => _save(_finish),
          child: _controller.saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Selesai'),
        ),
        const SizedBox(height: 16),
        SecondaryButton(
          onPressed: _controller.saving ? null : () => _save(_addAnother),
          child: const Text('Tambah Lagi'),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack, required this.onUpload});

  final VoidCallback onBack;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 24, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Kembali',
            onPressed: onBack,
            icon: const FigmaIcon('arrow_left'),
          ),
          const Expanded(
            child: Text(
              'Manual Logging',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: textDark,
              ),
            ),
          ),
          InkWell(
            onTap: onUpload,
            borderRadius: BorderRadius.circular(21),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(21),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FigmaIcon('upload_plus'),
                  SizedBox(width: 4),
                  Text(
                    'Upload',
                    style: TextStyle(fontSize: 10, color: textLight),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kolom kategori yang kelihatan seperti dropdown dan membuka bottom sheet.
class _CategoryField extends StatelessWidget {
  const _CategoryField({
    required this.label,
    required this.loading,
    required this.failed,
    required this.onTap,
  });

  final String? label;
  final bool loading;
  final bool failed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = failed
        ? 'Kategori gagal dimuat. Ketuk untuk coba lagi.'
        : loading
        ? 'Memuat kategori...'
        : label ?? 'Tentukan kategori';
    final hasValue = label != null && !failed && !loading;
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(6),
      child: InputDecorator(
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 12,
                  color: hasValue ? textDark : textHint,
                ),
              ),
            ),
            const FigmaIcon('chevron_field'),
          ],
        ),
      ),
    );
  }
}

/// Baris "transaksi pribadi" di dalam kotak, dengan sakelar kecil.
class _PersonalField extends StatelessWidget {
  const _PersonalField({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: fieldFill,
        border: Border.all(color: neutralLine),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Tandai sebagai transaksi pribadi',
              style: TextStyle(
                fontSize: 12,
                color: value ? textDark : textHint,
              ),
            ),
          ),
          SizedBox(
            width: 32,
            height: 20,
            child: FittedBox(
              child: Switch(
                value: value,
                onChanged: onChanged,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                thumbColor: const WidgetStatePropertyAll(Colors.white),
                trackColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? primary
                      : textHint,
                ),
                trackOutlineColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddAccountDialog extends StatefulWidget {
  const _AddAccountDialog();

  @override
  State<_AddAccountDialog> createState() => _AddAccountDialogState();
}

class _AddAccountDialogState extends State<_AddAccountDialog> {
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Akun'),
      content: TextField(
        controller: _field,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(hintText: 'cth: OVO, BCA'),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_field.text),
          child: const Text('Tambah'),
        ),
      ],
    );
  }
}
