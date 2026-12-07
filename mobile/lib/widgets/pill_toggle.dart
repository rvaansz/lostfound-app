import 'package:flutter/material.dart';

class PillOption<T> {
  const PillOption({required this.value, required this.label, required this.icon});

  final T value;
  final String label;
  final IconData icon;
}

/// Pilihan berbentuk pil dengan penanda yang bergeser halus.
class PillToggle<T> extends StatelessWidget {
  const PillToggle({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<PillOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selectedIndex = options.indexWhere((o) => o.value == value);

    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withAlpha(140),
        borderRadius: BorderRadius.circular(26),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / options.length;

          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                left: width * (selectedIndex < 0 ? 0 : selectedIndex),
                top: 0,
                bottom: 0,
                width: width,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: scheme.primary.withAlpha(70),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (final option in options)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(option.value),
                        child: Center(
                          child: TweenAnimationBuilder<Color?>(
                            tween: ColorTween(
                              end: option.value == value
                                  ? scheme.onPrimary
                                  : scheme.onSurfaceVariant,
                            ),
                            duration: const Duration(milliseconds: 250),
                            builder: (context, color, _) => Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(option.icon, size: 18, color: color),
                                const SizedBox(width: 6),
                                Text(
                                  option.label,
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
