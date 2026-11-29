import 'package:material_ui/material_ui.dart';

import 'design_styles.dart';

/// Chip akun pembayaran seperti "Gopay" dan "Tambah Akun".
/// Kalau [selected] true, latar biru.
class OptionChip extends StatelessWidget {
  const OptionChip({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;

  /// Nama ikon Figma, lihat [FigmaIcon].
  final String? icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final foreground = selected ? neutralLine : primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.white,
          border: Border.all(color: primary),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[FigmaIcon(icon!), const SizedBox(width: 6)],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pilihan di bagian atas seperti "Pengeluaran" dan "Hari ini":
/// ikon dalam lingkaran biru di kiri, panah bawah di ujung kanan.
class SelectorChip extends StatelessWidget {
  const SelectorChip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;

  /// Nama ikon Figma, lihat [FigmaIcon].
  final String icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(23),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          border: Border.all(color: primary),
          borderRadius: BorderRadius.circular(23),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 8,
              backgroundColor: primary,
              child: FigmaIcon(icon),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ),
            const FigmaIcon('chevron_small'),
          ],
        ),
      ),
    );
  }
}
