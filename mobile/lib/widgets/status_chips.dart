import 'package:flutter/material.dart';

class LabelChip extends StatelessWidget {
  const LabelChip({super.key, required this.label, required this.color});

  final String label;
  final MaterialColor color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color.shade900,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'open' => ('Terbuka', Colors.green),
      'in_verification' => ('Dalam verifikasi', Colors.orange),
      'completed' => ('Selesai', Colors.grey),
      _ => (status, Colors.grey),
    };
    return LabelChip(label: label, color: color);
  }
}

class TypeChip extends StatelessWidget {
  const TypeChip({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    return type == 'lost'
        ? const LabelChip(label: 'Hilang', color: Colors.red)
        : const LabelChip(label: 'Ditemukan', color: Colors.blue);
  }
}

class ClaimStatusChip extends StatelessWidget {
  const ClaimStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'pending' => ('Menunggu verifikasi', Colors.orange),
      'approved' => ('Disetujui', Colors.green),
      'rejected' => ('Ditolak', Colors.red),
      _ => (status, Colors.grey),
    };
    return LabelChip(label: label, color: color);
  }
}
