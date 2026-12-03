import 'package:flutter/material.dart';
import 'package:lostfound/core/paged_controller.dart';
import 'package:lostfound/widgets/message_view.dart';

class PagedListView<T> extends StatefulWidget {
  const PagedListView({
    super.key,
    required this.controller,
    required this.itemBuilder,
    required this.emptyText,
  });

  final PagedController<T> controller;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyText;

  @override
  State<PagedListView<T>> createState() => _PagedListViewState<T>();
}

class _PagedListViewState<T> extends State<PagedListView<T>> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollCtrl.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      widget.controller.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;

        if (c.items.isEmpty && (c.isLoading || !c.hasLoaded)) {
          return const Center(child: CircularProgressIndicator());
        }

        if (c.items.isEmpty && c.error != null) {
          return MessageView(
            icon: Icons.cloud_off,
            text: c.error!,
            actionLabel: 'Coba lagi',
            onAction: () => c.refresh(clear: true),
          );
        }

        if (c.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: c.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: MediaQuery.sizeOf(context).height * 0.2),
                MessageView(icon: Icons.inbox_outlined, text: widget.emptyText),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: c.refresh,
          child: ListView.builder(
            controller: _scrollCtrl,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: c.items.length + 1,
            itemBuilder: (context, index) {
              if (index == c.items.length) return _buildFooter(c);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: widget.itemBuilder(context, c.items[index]),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildFooter(PagedController<T> c) {
    if (c.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (c.loadMoreFailed) {
      return TextButton(
        onPressed: () => c.loadMore(retry: true),
        child: const Text('Gagal memuat. Coba lagi'),
      );
    }
    return const SizedBox.shrink();
  }
}
