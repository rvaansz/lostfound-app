import 'package:flutter/material.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/core/formatters.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/services/item_service.dart';
import 'package:lostfound/widgets/item_photo.dart';
import 'package:lostfound/widgets/status_chips.dart';
import 'package:provider/provider.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.item});

  final Item item;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late Item _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    _refresh();
  }

  /// Tampilkan data dari daftar dulu, lalu perbarui agar status terbaru.
  Future<void> _refresh() async {
    try {
      final fresh = await context.read<ItemService>().fetchItem(_item.id);
      if (mounted) setState(() => _item = fresh);
    } on ApiException {
      // Tetap tampilkan data yang sudah ada.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = _item;

    final when = item.eventTime == null
        ? formatDate(item.eventDate)
        : '${formatDate(item.eventDate)}, ${item.eventTime}';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Barang')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: ItemPhoto(url: item.photoUrl),
            ),
          ),
          const SizedBox(height: 16),
          Text(item.name, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              TypeChip(type: item.type),
              StatusChip(status: item.status),
            ],
          ),
          const SizedBox(height: 16),
          _InfoRow(
            icon: Icons.category_outlined,
            label: 'Kategori',
            value: item.category?.name ?? '-',
          ),
          _InfoRow(
            icon: Icons.place_outlined,
            label: 'Lokasi',
            value: item.location?.name ?? '-',
          ),
          _InfoRow(
            icon: Icons.event_outlined,
            label: item.isLost ? 'Hilang pada' : 'Ditemukan pada',
            value: when,
          ),
          _InfoRow(
            icon: Icons.person_outline,
            label: 'Pelapor',
            value: item.reporter?.name ?? '-',
          ),
          _InfoRow(
            icon: Icons.schedule,
            label: 'Dilaporkan',
            value: formatDateTime(item.createdAt),
          ),
          const Divider(height: 32),
          Text('Deskripsi', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(item.description),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
