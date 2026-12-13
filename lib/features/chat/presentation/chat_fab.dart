import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Tombol mengambang untuk membuka AI Chat. Warna dan bayangannya mengikuti
/// tombol "Catat" di navbar, ikonnya sama dengan tombol "Buka AI Chat".
class ChatFab extends StatelessWidget {
  const ChatFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  /// Ruang bawah untuk konten yang bisa digulir, supaya tidak tertutup tombol.
  static const clearance = 88.0;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x4D004CFF),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: FloatingActionButton(
        heroTag: null,
        tooltip: 'Buka AI Chat',
        onPressed: onPressed,
        backgroundColor: const Color(0xFF004CFF),
        shape: const CircleBorder(
          side: BorderSide(color: Colors.white, width: 2),
        ),
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        child: SvgPicture.asset(
          'assets/icons/voice-chat.svg',
          width: 24,
          height: 24,
          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        ),
      ),
    );
  }
}
