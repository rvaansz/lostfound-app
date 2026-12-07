import 'package:flutter/material.dart';

/// Foto barang dengan latar saat memuat dan efek muncul halus.
class ItemPhoto extends StatelessWidget {
  const ItemPhoto({super.key, required this.url, this.fit = BoxFit.cover});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(Icons.image_not_supported_outlined, color: scheme.outline),
      ),
    );

    if (url == null) return placeholder;

    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Image.network(
        url!,
        fit: fit,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;

          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            child: child,
          );
        },
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }
}
