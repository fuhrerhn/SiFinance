import 'package:material_ui/material_ui.dart';

/// Menampilkan popup konfirmasi hapus. Mengembalikan true kalau pengguna
/// menekan "Hapus budget", false kalau "Batal" atau menutup popup.
Future<bool> showDeleteBudgetDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => const _DeleteBudgetDialog(),
  );
  return confirmed ?? false;
}

class _DeleteBudgetDialog extends StatelessWidget {
  const _DeleteBudgetDialog();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.delete_outline, size: 48, color: colors.error),
              const SizedBox(height: 8),
              Text(
                'Hapus Budget',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: colors.error,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Apakah kamu yakin ingin menghapus kategori budget ini?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.error,
                  foregroundColor: colors.onError,
                  minimumSize: const Size.fromHeight(44),
                ),
                child: const Text('Hapus budget'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.error,
                  side: BorderSide(color: colors.error),
                  minimumSize: const Size.fromHeight(44),
                ),
                child: const Text('Batal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
