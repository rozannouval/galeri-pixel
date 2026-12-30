import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

class FloatingNavItem {
  const FloatingNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Modern floating pill bottom navigation bar whose active indicator pill
/// slides continuously in sync with [pageController].
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    this.showLabels = false,
    this.glass = false,
    required this.items,
    required this.selectedIndex,
    required this.pageController,
    required this.onSelect,
  });

  final bool showLabels, glass;
  final List<FloatingNavItem> items;
  final int selectedIndex;
  final PageController pageController;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = items.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.35),
        color: scheme.surfaceContainerHighest.withValues(
          alpha: glass ? 0.54 : 0.96,
        ),
        shape: StadiumBorder(
          side: BorderSide(
            color: glass
                ? Colors.white54
                : scheme.outlineVariant.withValues(alpha: 0.5),
            width: 0.8,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: BackdropFilter(
          enabled: glass,
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: glass
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white24,
                        Colors.transparent,
                        Colors.white12,
                      ],
                    )
                  : null,
            ),
            child: SizedBox(
              height: showLabels ? 68 : 56,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final itemWidth = constraints.maxWidth / count;
                    return ListenableBuilder(
                      listenable: pageController,
                      builder: (context, _) {
                        final rawPage =
                            pageController.hasClients &&
                                pageController.position.haveDimensions
                            ? (pageController.page ?? selectedIndex.toDouble())
                            : selectedIndex.toDouble();
                        final page = rawPage.clamp(0.0, (count - 1).toDouble());
                        final activeIdx = page.round();

                        return Stack(
                          children: [
                            // Continuously sliding active indicator pill
                            Positioned(
                              left: page * itemWidth,
                              top: 0,
                              bottom: 0,
                              width: itemWidth,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: scheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                for (var i = 0; i < count; i++)
                                  Expanded(
                                    child: Semantics(
                                      button: true,
                                      selected: i == activeIdx,
                                      label: items[i].label,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(28),
                                        onTap: () => onSelect(i),
                                        child: Center(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Transform.scale(
                                                scale:
                                                    1.12 -
                                                    0.12 *
                                                        (page - i).abs().clamp(
                                                          0.0,
                                                          1.0,
                                                        ),
                                                child: Icon(
                                                  i == activeIdx
                                                      ? items[i].selectedIcon
                                                      : items[i].icon,
                                                  size: showLabels ? 22 : 24,
                                                  color: i == activeIdx
                                                      ? scheme
                                                            .onSecondaryContainer
                                                      : scheme.onSurfaceVariant,
                                                ),
                                              ),
                                              if (showLabels) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  items[i].label,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: i == activeIdx
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                    color: i == activeIdx
                                                        ? scheme
                                                              .onSecondaryContainer
                                                        : scheme
                                                              .onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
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
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
