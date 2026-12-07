import 'package:flutter/material.dart';

/// Warna latar dan teks untuk label berwarna, menyesuaikan tema terang atau gelap.
(Color background, Color foreground) tintFor(BuildContext context, MaterialColor color) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return isDark
      ? (color.shade800.withAlpha(110), color.shade200)
      : (color.shade100, color.shade800);
}

class LabelChip extends StatelessWidget {
  const LabelChip({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final MaterialColor color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = tintFor(context, color);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      'open' => ('Terbuka', Colors.green, Icons.fiber_manual_record),
      'in_verification' => ('Dalam verifikasi', Colors.orange, Icons.hourglass_top_rounded),
      'completed' => ('Selesai', Colors.grey, Icons.check_circle_rounded),
      _ => (status, Colors.grey, Icons.info_outline_rounded),
    };
    return LabelChip(label: label, color: color, icon: icon);
  }
}

class TypeChip extends StatelessWidget {
  const TypeChip({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    return type == 'lost'
        ? const LabelChip(label: 'Hilang', color: Colors.red, icon: Icons.search_off_rounded)
        : const LabelChip(
            label: 'Ditemukan',
            color: Colors.blue,
            icon: Icons.inventory_2_outlined,
          );
  }
}

class ClaimStatusChip extends StatelessWidget {
  const ClaimStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      'pending' => ('Menunggu verifikasi', Colors.orange, Icons.hourglass_top_rounded),
      'approved' => ('Disetujui', Colors.green, Icons.check_circle_rounded),
      'rejected' => ('Ditolak', Colors.red, Icons.cancel_rounded),
      _ => (status, Colors.grey, Icons.info_outline_rounded),
    };
    return LabelChip(label: label, color: color, icon: icon);
  }
}
