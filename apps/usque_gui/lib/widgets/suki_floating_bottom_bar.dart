import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/usque_motion.dart';

class SukiBottomBarItem {
  const SukiBottomBarItem({
    required this.icon,
    required this.label,
    required this.tooltip,
  });

  final IconData icon;
  final String label;
  final String tooltip;
}

/// Floating capsule navigation bar modeled after SukiSU-Nova's
/// `BottomBarMaterial`.
class SukiFloatingBottomBar extends StatelessWidget {
  const SukiFloatingBottomBar({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.blurEnabled = true,
    super.key,
  });

  final List<SukiBottomBarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool blurEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pillSurface = blurEnabled
        ? scheme.surfaceContainerHighest.withValues(alpha: 0.78)
        : scheme.surfaceContainerHighest;

    Widget bar = Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: pillSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List<Widget>.generate(items.length, (index) {
          final item = items[index];
          final selected = index == selectedIndex;
          return Expanded(
            child: _FloatingPillTab(
              item: item,
              selected: selected,
              onTap: () => onSelected(index),
            ),
          );
        }),
      ),
    );

    if (blurEnabled) {
      bar = ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: bar,
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: bar,
          ),
        ),
      ),
    );
  }
}

class _FloatingPillTab extends StatelessWidget {
  const _FloatingPillTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final SukiBottomBarItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;

    return Tooltip(
      message: item.tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        label: item.tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: AnimatedContainer(
              duration: UsqueMotion.of(context, UsqueMotion.fast),
              curve: UsqueMotion.standard,
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: selected ? scheme.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(item.icon, size: 20, color: foreground),
                  const SizedBox(height: 2),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      letterSpacing: 0,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
