import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:lostfound/core/theme.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/models/item_filter.dart';
import 'package:lostfound/providers/auth_provider.dart';
import 'package:lostfound/providers/items_provider.dart';
import 'package:lostfound/providers/master_data_provider.dart';
import 'package:lostfound/screens/dashboard/filter_sheet.dart';
import 'package:lostfound/screens/items/item_detail_screen.dart';
import 'package:lostfound/screens/items/item_form_screen.dart';
import 'package:lostfound/widgets/fade_slide_in.dart';
import 'package:lostfound/widgets/item_card.dart';
import 'package:lostfound/widgets/message_view.dart';
import 'package:lostfound/widgets/pill_toggle.dart';
import 'package:lostfound/widgets/shimmer.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  bool _showFab = true;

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

    // Tombol Lapor menyingkir saat menggulir ke bawah dan kembali saat menggulir ke atas.
    final direction = position.userScrollDirection;
    if (direction == ScrollDirection.reverse && _showFab) {
      setState(() => _showFab = false);
    } else if (direction == ScrollDirection.forward && !_showFab) {
      setState(() => _showFab = true);
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      context.read<ItemsProvider>().setQuery(value);
    });
  }

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() {});
    context.read<ItemsProvider>().setQuery('');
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

  Future<void> _createReport() async {
    final type = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ReportOption(
                icon: Icons.search_off_rounded,
                color: Colors.red,
                title: 'Saya kehilangan barang',
                subtitle: 'Buat laporan kehilangan',
                onTap: () => Navigator.of(sheetContext).pop('lost'),
              ),
              _ReportOption(
                icon: Icons.inventory_2_outlined,
                color: Colors.blue,
                title: 'Saya menemukan barang',
                subtitle: 'Buat laporan penemuan',
                onTap: () => Navigator.of(sheetContext).pop('found'),
              ),
            ],
          ),
        ),
      ),
    );
    if (type == null || !mounted) return;

    final created = await Navigator.of(context).push<Item>(
      MaterialPageRoute(builder: (_) => ItemFormScreen(type: type)),
    );
    if (created == null || !mounted) return;

    context.read<ItemsProvider>().switchTo(created.type);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Laporan berhasil dikirim')),
    );
  }

  Future<void> _openDetail(Item item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemDetailScreen(item: item, heroTag: 'dash-${item.id}'),
      ),
    );
    if (mounted) context.read<ItemsProvider>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ItemsProvider>();

    return Scaffold(
      floatingActionButton: IgnorePointer(
        ignoring: !_showFab,
        child: AnimatedSlide(
          offset: _showFab ? Offset.zero : const Offset(0, 2),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: _showFab ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: FloatingActionButton.extended(
              onPressed: _createReport,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Lapor'),
            ),
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: items.refresh,
          child: CustomScrollView(
            controller: _scrollCtrl,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(items)),
              ..._buildListSlivers(items),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ItemsProvider items) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final master = context.watch<MasterDataProvider>();
    final user = context.watch<AuthProvider>().user;

    final name = user?.name.trim() ?? '';
    final firstName = name.isEmpty ? 'Teman' : name.split(' ').first;
    final filterCount = items.filter.activeCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeSlideIn(
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    gradient: AppColors.brandGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, $firstName 👋',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Ada barang yang hilang atau ditemukan?',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Filter',
                  onPressed: _openFilter,
                  icon: Badge(
                    isLabelVisible: filterCount > 0,
                    label: Text('$filterCount'),
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: _buildSearchField(scheme),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: PillToggle<String>(
              options: const [
                PillOption(value: 'lost', label: 'Hilang', icon: Icons.search_off_rounded),
                PillOption(
                  value: 'found',
                  label: 'Ditemukan',
                  icon: Icons.inventory_2_outlined,
                ),
              ],
              value: items.type,
              onChanged: items.setType,
            ),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: const Duration(milliseconds: 180),
            child: _buildCategoryChips(items, master),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(ColorScheme scheme) {
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextField(
      controller: _searchCtrl,
      onChanged: _onSearchChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari dompet, kunci, HP...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _searchCtrl.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.close_rounded),
                onPressed: _clearSearch,
              ),
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: border(scheme.outlineVariant),
        enabledBorder: border(scheme.outlineVariant),
        focusedBorder: border(scheme.primary, 1.6),
      ),
    );
  }

  Widget _buildCategoryChips(ItemsProvider items, MasterDataProvider master) {
    if (master.categories.isEmpty) return const SizedBox(height: 40);

    final selected = items.filter.categoryId;

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _categoryChip(
            label: 'Semua',
            selected: selected == null,
            onSelected: () => items.applyFilter(items.filter.withCategory(null)),
          ),
          for (final category in master.categories)
            _categoryChip(
              label: category.name,
              selected: selected == category.id,
              onSelected: () =>
                  items.applyFilter(items.filter.withCategory(category.id)),
            ),
        ],
      ),
    );
  }

  Widget _categoryChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        shape: const StadiumBorder(),
        onSelected: (_) {
          if (!selected) onSelected();
        },
      ),
    );
  }

  List<Widget> _buildListSlivers(ItemsProvider items) {
    if (items.isLoading && items.items.isEmpty) {
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
          sliver: SliverList.builder(
            itemCount: 3,
            itemBuilder: (context, index) => const Padding(
              padding: EdgeInsets.only(bottom: 20),
              child: ItemCardSkeleton(),
            ),
          ),
        ),
      ];
    }

    if (items.error != null && items.items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MessageView(
            icon: Icons.cloud_off_rounded,
            text: items.error!,
            actionLabel: 'Coba lagi',
            onAction: () => items.refresh(clear: true),
          ),
        ),
      ];
    }

    if (items.items.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MessageView(
            icon: Icons.inbox_outlined,
            text: 'Belum ada laporan yang cocok',
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
        sliver: SliverList.builder(
          itemCount: items.items.length + 1,
          itemBuilder: (context, index) {
            if (index == items.items.length) return _buildFooter(items);

            final item = items.items[index];
            return FadeSlideIn(
              key: ValueKey(item.id),
              keepAlive: true,
              delay: Duration(milliseconds: (index % 6) * 60),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ItemCard(
                  item: item,
                  heroTag: 'dash-${item.id}',
                  onTap: () => _openDetail(item),
                ),
              ),
            );
          },
        ),
      ),
    ];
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

class _ReportOption extends StatelessWidget {
  const _ReportOption({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final MaterialColor color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: isDark ? color.shade800.withAlpha(110) : color.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: isDark ? color.shade200 : color.shade800),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}
