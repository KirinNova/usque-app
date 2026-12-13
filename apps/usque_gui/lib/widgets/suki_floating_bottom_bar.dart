import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/usque_motion.dart';

class SukiBottomBarItem {
  const SukiBottomBarItem({
    required this.icon,
    required this.label,
    required this.tooltip,
    this.badgeCount,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final int? badgeCount;
}

/// Floating capsule navigation bar matching SukiSU-Nova's `BottomBarMaterial`:
/// the active tab expands into a primary-colored pill showing icon + label,
/// while inactive tabs display compact icons (with optional badge counts).
class SukiFloatingBottomBar extends StatelessWidget {
  const SukiFloatingBottomBar({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.blurEnabled = true,
    this.showBadges = true,
    super.key,
  });

  final List<SukiBottomBarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool blurEnabled;
  final bool showBadges;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pillSurface = blurEnabled
        ? scheme.surfaceContainerHigh.withValues(alpha: 0.84)
        : scheme.surfaceContainerHigh;

    Widget bar = Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: pillSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List<Widget>.generate(items.length, (index) {
          final item = items[index];
          final selected = index == selectedIndex;
          return Expanded(
            flex: selected ? 2 : 1,
            child: _FloatingPillTab(
              item: item,
              selected: selected,
              showBadge: showBadges,
              onTap: () => onSelected(index),
            ),
          );
        }),
      ),
    );

    if (blurEnabled) {
      bar = RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: bar,
          ),
        ),
      );
    } else {
      bar = RepaintBoundary(child: bar);
    }

    final narrow = MediaQuery.sizeOf(context).width < 380;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(narrow ? 12 : 20, 8, narrow ? 12 : 20, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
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
    required this.showBadge,
    required this.onTap,
  });

  final SukiBottomBarItem item;
  final bool selected;
  final bool showBadge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    final badge = showBadge && !selected && (item.badgeCount ?? 0) > 0
        ? item.badgeCount
        : null;

    Widget iconWidget = Icon(item.icon, size: 22, color: foreground);
    if (badge != null) {
      iconWidget = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          iconWidget,
          Positioned(
            top: -5,
            right: -9,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(999),
              ),
              alignment: Alignment.center,
              child: Text(
                badge > 99 ? '99+' : '$badge',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 9.5,
                  height: 1.1,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w700,
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ),
        ],
      );
    }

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
              height: 50,
              padding: EdgeInsets.symmetric(horizontal: selected ? 12 : 6),
              decoration: BoxDecoration(
                color: selected ? scheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  iconWidget,
                  if (selected) ...<Widget>[
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: foreground,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
