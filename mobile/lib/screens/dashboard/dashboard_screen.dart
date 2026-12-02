import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lostfound/providers/auth_provider.dart';
import 'package:lostfound/providers/items_provider.dart';
import 'package:lostfound/providers/master_data_provider.dart';
import 'package:lostfound/models/item_filter.dart';
import 'package:lostfound/screens/dashboard/filter_sheet.dart';
import 'package:lostfound/screens/items/item_detail_screen.dart';
import 'package:lostfound/widgets/item_card.dart';
import 'package:provider/provider.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/screens/items/item_form_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _searchCtrl.text = context.read<ItemsProvider>().query;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ItemsProvider>().refresh(clear: true);
      context.read<MasterDataProvider>().load();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollCtrl.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      context.read<ItemsProvider>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      context.read<ItemsProvider>().setQuery(value);
    });
  }

  Future<void> _openFilter() async {
    final provider = context.read<ItemsProvider>();
    final result = await showModalBottomSheet<ItemFilter>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FilterSheet(initial: provider.filter),
    );
    if (result != null) provider.applyFilter(result);
  }

  Future<void> _openDetail(Item item) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)));
    if (mounted) context.read<ItemsProvider>().refresh();
  }

  Future<void> _createReport() async {
    final type = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.search_off),
              title: const Text('Saya kehilangan barang'),
              subtitle: const Text('Buat laporan kehilangan'),
              onTap: () => Navigator.of(sheetContext).pop('lost'),
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Saya menemukan barang'),
              subtitle: const Text('Buat laporan penemuan'),
              onTap: () => Navigator.of(sheetContext).pop('found'),
            ),
          ],
        ),
      ),
    );
    if (type == null || !mounted) return;

    final created = await Navigator.of(
      context,
    ).push<Item>(MaterialPageRoute(builder: (_) => ItemFormScreen(type: type)));
    if (created == null || !mounted) return;

    context.read<ItemsProvider>().switchTo(created.type);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Laporan berhasil dikirim')));
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ItemsProvider>();
    final filterCount = items.filter.activeCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LostFound'),
        actions: [
          IconButton(
            tooltip: 'Filter',
            onPressed: _openFilter,
            icon: Badge(
              isLabelVisible: filterCount > 0,
              label: Text('$filterCount'),
              child: const Icon(Icons.filter_list),
            ),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createReport,
        icon: const Icon(Icons.add),
        label: const Text('Lapor'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Cari nama atau deskripsi barang',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'lost',
                    label: Text('Hilang'),
                    icon: Icon(Icons.search_off),
                  ),
                  ButtonSegment(
                    value: 'found',
                    label: Text('Ditemukan'),
                    icon: Icon(Icons.inventory_2_outlined),
                  ),
                ],
                selected: {items.type},
                onSelectionChanged: (selection) =>
                    items.setType(selection.first),
              ),
            ),
          ),
          Expanded(child: _buildList(items)),
        ],
      ),
    );
  }

  Widget _buildList(ItemsProvider items) {
    if (items.isLoading && items.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.error != null && items.items.isEmpty) {
      return _Message(
        icon: Icons.cloud_off,
        text: items.error!,
        actionLabel: 'Coba lagi',
        onAction: () => items.refresh(clear: true),
      );
    }

    if (items.items.isEmpty) {
      return const _Message(
        icon: Icons.inbox_outlined,
        text: 'Belum ada laporan yang cocok',
      );
    }

    return RefreshIndicator(
      onRefresh: () => items.refresh(),
      child: ListView.builder(
        controller: _scrollCtrl,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: items.items.length + 1,
        itemBuilder: (context, index) {
          if (index == items.items.length) return _buildFooter(items);

          final item = items.items[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ItemCard(item: item, onTap: () => _openDetail(item)),
          );
        },
      ),
    );
  }

  Widget _buildFooter(ItemsProvider items) {
    if (items.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (items.loadMoreFailed) {
      return TextButton(
        onPressed: () => items.loadMore(retry: true),
        child: const Text('Gagal memuat. Coba lagi'),
      );
    }
    return const SizedBox.shrink();
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
