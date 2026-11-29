import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Warna dan tombol dari desain Figma Manual Logging.
const textDark = Color(0xFF101828);
const textHint = Color(0xFF9DA0A7);
const textLight = Color(0xFFFCFCFC);
const fieldFill = Color(0xFFFCFCFC);
const neutralLine = Color(0xFFE7E8EA);

final _buttonShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(6),
);

const _buttonText = TextStyle(fontFamily: 'Poppins', fontSize: 16);

/// Tombol biru penuh seperti "Selesai" dan "Simpan".
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.child, this.onPressed});

  final Widget child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: textLight,
        minimumSize: const Size.fromHeight(48),
        shape: _buttonShape,
        textStyle: _buttonText,
      ),
      child: child,
    );
  }
}

/// Tombol bergaris biru seperti "Tambah Lagi" dan "Batal".
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.child, this.onPressed});

  final Widget child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        side: BorderSide(color: primary, width: 2),
        minimumSize: const Size.fromHeight(48),
        shape: _buttonShape,
        textStyle: _buttonText,
      ),
      child: child,
    );
  }
}

/// Ikon SVG dari Figma, dipakai dengan ukuran aslinya.
class FigmaIcon extends StatelessWidget {
  const FigmaIcon(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset('assets/icons/ml_$name.svg');
  }
}
