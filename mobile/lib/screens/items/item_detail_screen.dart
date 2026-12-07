import 'package:flutter/material.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/core/formatters.dart';
import 'package:lostfound/core/theme.dart';
import 'package:lostfound/models/claim.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/providers/auth_provider.dart';
import 'package:lostfound/screens/claims/claim_form_screen.dart';
import 'package:lostfound/screens/claims/item_claims_screen.dart';
import 'package:lostfound/screens/items/photo_viewer_screen.dart';
import 'package:lostfound/services/item_service.dart';
import 'package:lostfound/widgets/fade_slide_in.dart';
import 'package:lostfound/widgets/item_photo.dart';
import 'package:lostfound/widgets/status_chips.dart';
import 'package:provider/provider.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.item, this.heroTag});

  final Item item;

  /// Sama dengan heroTag pada kartu yang diketuk, agar foto beranimasi mulus.
  final String? heroTag;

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

  Future<void> _openClaimForm() async {
    final claim = await Navigator.of(context).push<Claim>(
      MaterialPageRoute(builder: (_) => ClaimFormScreen(item: _item)),
    );
    if (claim == null || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Klaim berhasil diajukan. Menunggu verifikasi penemu.'),
      ),
    );
    _refresh();
  }

  Future<void> _openClaims() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ItemClaimsScreen(item: _item)),
    );
    if (mounted) _refresh();
  }

  void _openPhoto() {
    final url = _item.photoUrl;
    if (url == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PhotoViewerScreen(url: url)),
    );
  }

  Widget _note(String text) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withAlpha(140),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 20, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  /// Aksi utama di bagian bawah layar. Null jika tidak ada aksi untuk pengguna ini.
  Widget? _buildAction(Item item) {
    final user = context.watch<AuthProvider>().user;
    final isOwner = user != null && item.reporter?.id == user.id;
    final isAdmin = user?.isAdmin ?? false;

    if (item.isFound && (isOwner || isAdmin)) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _openClaims,
          icon: const Icon(Icons.fact_check_outlined),
          label: const Text('Lihat klaim'),
        ),
      );
    }

    if (item.isFound && item.status == 'completed') {
      return _note('Barang ini sudah dikembalikan kepada pemiliknya.');
    }

    if (item.isFound && !isOwner) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _openClaimForm,
          icon: const Icon(Icons.verified_user_outlined),
          label: const Text('Ajukan klaim'),
        ),
      );
    }

    if (item.isLost && !isOwner && item.status == 'open') {
      return _note(
        'Menemukan barang ini? Buat laporan penemuan lewat tombol Lapor di '
        'beranda agar pemiliknya bisa mengklaim.',
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final item = _item;
    final hasPhoto = item.photoUrl != null;
    final action = _buildAction(item);

    final when = item.eventTime == null
        ? formatDate(item.eventDate)
        : '${formatDate(item.eventDate)}, ${item.eventTime}';

    Widget photo = ItemPhoto(url: item.photoUrl);
    if (hasPhoto && widget.heroTag != null) {
      photo = Hero(tag: widget.heroTag!, child: photo);
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: hasPhoto ? 340 : 220,
            backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withAlpha(90),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasPhoto)
                    GestureDetector(onTap: _openPhoto, child: photo)
                  else
                    DecoratedBox(
                      decoration: const BoxDecoration(gradient: AppColors.brandGradient),
                      child: Center(
                        child: Icon(
                          item.isLost ? Icons.search_off_rounded : Icons.inventory_2_outlined,
                          size: 72,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                          colors: [Colors.black.withAlpha(110), Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -1,
                    child: Container(
                      height: 28,
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              child: FadeSlideIn(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        TypeChip(type: item.type),
                        StatusChip(status: item.status),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      item.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Dilaporkan ${formatDateTime(item.createdAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: scheme.outlineVariant.withAlpha(110),
                        ),
                      ),
                      child: Column(
                        children: [
                          _InfoTile(
                            icon: Icons.sell_outlined,
                            label: 'Kategori',
                            value: item.category?.name ?? '-',
                          ),
                          _InfoTile(
                            icon: Icons.place_outlined,
                            label: 'Lokasi',
                            value: item.location?.name ?? '-',
                          ),
                          _InfoTile(
                            icon: Icons.event_outlined,
                            label: item.isLost ? 'Hilang pada' : 'Ditemukan pada',
                            value: when,
                          ),
                          _InfoTile(
                            icon: Icons.person_outline_rounded,
                            label: 'Pelapor',
                            value: item.reporter?.name ?? '-',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Deskripsi',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.description,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: action == null
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(
                  top: BorderSide(color: scheme.outlineVariant.withAlpha(110)),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: action,
                ),
              ),
            ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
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
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
