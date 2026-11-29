import 'package:material_ui/material_ui.dart';

import '../../domain/manual_transaction.dart';
import 'design_styles.dart';

/// Ketiga fungsi di bawah membuka bottom sheet dan mengembalikan pilihan
/// pengguna. Hasilnya null kalau pengguna menekan Batal atau menutup sheet.

const _scrim = Color(0x80101828);
const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
);
const _expenseColor = Color(0xFFFF1744);
const _incomeColor = Color(0xFF00A153);

Future<TransactionType?> showTypeSheet(
  BuildContext context,
  TransactionType current,
) {
  return showModalBottomSheet<TransactionType>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    barrierColor: _scrim,
    shape: _sheetShape,
    builder: (_) => _TypeSheet(current: current),
  );
}

Future<DateTime?> showDateSheet(
  BuildContext context, {
  required DateTime current,
  required DateTime today,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    barrierColor: _scrim,
    shape: _sheetShape,
    builder: (_) => _DateSheet(current: current, today: today),
  );
}

Future<LogCategory?> showCategorySheet(
  BuildContext context, {
  required List<LogCategory> categories,
  required LogCategory? current,
  required TransactionType type,
}) {
  return showModalBottomSheet<LogCategory>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    barrierColor: _scrim,
    shape: _sheetShape,
    builder: (_) =>
        _CategorySheet(categories: categories, current: current, type: type),
  );
}

/// Kerangka yang dipakai bersama: judul, isi, tombol Simpan dan Batal.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.child,
    required this.onSave,
  });

  final String title;
  final Widget child;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Container(width: 60, height: 3, color: textHint)),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: textDark,
              ),
            ),
            const SizedBox(height: 28),
            Flexible(child: child),
            const SizedBox(height: 32),
            PrimaryButton(onPressed: onSave, child: const Text('Simpan')),
            const SizedBox(height: 16),
            SecondaryButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu baris pilihan dengan ikon radio di kanan.
/// Kalau [boxed] true, baris diberi kotak seperti pilihan tipe transaksi.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.leading,
    this.labelColor = textDark,
    this.boxed = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget leading;
  final Color labelColor;
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        constraints: BoxConstraints(minHeight: boxed ? 40 : 26),
        padding: EdgeInsets.symmetric(horizontal: boxed ? 12 : 0),
        decoration: boxed
            ? BoxDecoration(
                color: fieldFill,
                border: Border.all(color: neutralLine),
                borderRadius: BorderRadius.circular(6),
              )
            : null,
        child: Row(
          children: [
            leading,
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: labelColor,
                  fontSize: boxed ? 12 : 10,
                  fontWeight: boxed ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
            ),
            FigmaIcon(selected ? 'radio_on' : 'radio_off'),
          ],
        ),
      ),
    );
  }
}

class _TypeSheet extends StatefulWidget {
  const _TypeSheet({required this.current});

  final TransactionType current;

  @override
  State<_TypeSheet> createState() => _TypeSheetState();
}

class _TypeSheetState extends State<_TypeSheet> {
  late TransactionType _selected = widget.current;

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'Pilih Tipe Transaksi',
      onSave: () => Navigator.of(context).pop(_selected),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ChoiceRow(
            boxed: true,
            label: TransactionType.expense.label,
            labelColor: _expenseColor,
            leading: const _TypeIcon('arrow_up', _expenseColor),
            selected: _selected == TransactionType.expense,
            onTap: () => setState(() => _selected = TransactionType.expense),
          ),
          const SizedBox(height: 12),
          _ChoiceRow(
            boxed: true,
            label: TransactionType.income.label,
            labelColor: _incomeColor,
            leading: const _TypeIcon('arrow_down', _incomeColor),
            selected: _selected == TransactionType.income,
            onTap: () => setState(() => _selected = TransactionType.income),
          ),
        ],
      ),
    );
  }
}

class _TypeIcon extends StatelessWidget {
  const _TypeIcon(this.icon, this.color);

  final String icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 8,
      backgroundColor: color,
      child: FigmaIcon(icon),
    );
  }
}

class _DateSheet extends StatefulWidget {
  const _DateSheet({required this.current, required this.today});

  final DateTime current;
  final DateTime today;

  @override
  State<_DateSheet> createState() => _DateSheetState();
}

class _DateSheetState extends State<_DateSheet> {
  late DateTime _selected = widget.current;

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'Pilih Tanggal Transaksi',
      onSave: () => Navigator.of(context).pop(_selected),
      child: SingleChildScrollView(
        child: CalendarDatePicker(
          initialDate: widget.current,
          firstDate: DateTime(2020),
          lastDate: widget.today,
          onDateChanged: (date) => _selected = date,
        ),
      ),
    );
  }
}

class _CategorySheet extends StatefulWidget {
  const _CategorySheet({
    required this.categories,
    required this.current,
    required this.type,
  });

  final List<LogCategory> categories;
  final LogCategory? current;
  final TransactionType type;

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  late LogCategory? _selected = widget.current;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final shown = widget.categories
        .where((c) => c.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return _SheetFrame(
      title: 'Pilih Kategori Transaksi',
      onSave: _selected == null
          ? null
          : () => Navigator.of(context).pop(_selected),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: (value) => setState(() => _query = value),
            style: const TextStyle(fontSize: 12, color: textDark),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Cari Kategori',
              hintStyle: const TextStyle(fontSize: 12, color: textHint),
              prefixIcon: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Center(widthFactor: 1, child: FigmaIcon('search')),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 42,
                minHeight: 38,
              ),
              filled: true,
              fillColor: neutralLine,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: shown.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('Kategori tidak ditemukan.')),
                  )
                : ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: _buildGroups(shown),
                  ),
          ),
        ],
      ),
    );
  }

  /// Judul kelompok diikuti kategorinya, antar kelompok diberi garis.
  List<Widget> _buildGroups(List<LogCategory> shown) {
    final groups = <String, List<LogCategory>>{};
    for (final category in shown) {
      final title =
          _groupTitles[category.name] ??
          (_hasFigmaGroup ? 'Lainnya' : 'Kategori ${widget.type.label}');
      groups.putIfAbsent(title, () => []).add(category);
    }
    // Urutan di dalam kelompok mengikuti desain, bukan abjad dari database.
    final order = _groupTitles.keys.toList();
    for (final items in groups.values) {
      if (items.every((c) => order.contains(c.name))) {
        items.sort(
          (a, b) => order.indexOf(a.name).compareTo(order.indexOf(b.name)),
        );
      }
    }
    // Urutan kelompok mengikuti desain, kelompok lain di belakang.
    final titles = [
      for (final title in _groupOrder)
        if (groups.containsKey(title)) title,
      for (final title in groups.keys)
        if (!_groupOrder.contains(title)) title,
    ];
    return [
      for (final (index, title) in titles.indexed) ...[
        if (index > 0) const Divider(height: 32, color: textHint),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
        ),
        const SizedBox(height: 6),
        for (final category in groups[title]!)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ChoiceRow(
              label: category.name,
              leading: _CategoryIcon(category),
              selected: _selected?.id == category.id,
              onTap: () => setState(() => _selected = category),
            ),
          ),
      ],
    ];
  }

  bool get _hasFigmaGroup =>
      widget.categories.any((c) => _groupTitles.containsKey(c.name));
}

/// Pengelompokan kategori seperti di Figma. Database belum punya kolom
/// kelompok, jadi dicocokkan lewat nama kategori.
const _groupOrder = ['Kebutuhan Sehari-Hari', 'Rumah Tangga'];
const _groupTitles = {
  'Makanan & Minuman': 'Kebutuhan Sehari-Hari',
  'Transportasi': 'Kebutuhan Sehari-Hari',
  'Kebutuhan Rumah Tangga': 'Rumah Tangga',
  'Tagihan & Utilitas': 'Rumah Tangga',
  'Hewan Peliharaan': 'Rumah Tangga',
  'Keluarga': 'Rumah Tangga',
};

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon(this.category);

  final LogCategory category;

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(category.colorHex) ?? const Color(0xFF667085);
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: switch (category.iconName) {
        // Ikon dari Figma, selain itu pakai ikon bawaan.
        'restaurant' => const Center(child: FigmaIcon('cup_soda')),
        'directions_bus' => const Center(child: FigmaIcon('car')),
        'shopping_basket' => const Center(child: FigmaIcon('basket')),
        'lightbulb' => const Center(child: FigmaIcon('lightbulb')),
        'pets' => const Center(child: FigmaIcon('pet')),
        'family' => const Center(child: FigmaIcon('family')),
        final name => Icon(_iconFor(name), size: 18, color: Colors.white),
      },
    );
  }
}

Color? _parseColor(String? hex) {
  if (hex == null || hex.length != 7) return null;
  final value = int.tryParse(hex.substring(1), radix: 16);
  return value == null ? null : Color(0xFF000000 | value);
}

/// Nama ikon di database (`kategori.icon_name`) dipetakan ke ikon Flutter.
IconData _iconFor(String? name) => switch (name) {
  'shopping_bag' => Icons.shopping_bag,
  'receipt' => Icons.receipt_long,
  'movie' => Icons.movie,
  'medical_services' => Icons.medical_services,
  'payments' => Icons.payments,
  'redeem' => Icons.redeem,
  'work' => Icons.work,
  'more_horiz' => Icons.more_horiz,
  _ => Icons.category,
};
