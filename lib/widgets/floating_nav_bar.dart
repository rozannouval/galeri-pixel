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
    final dark = scheme.brightness == Brightness.dark;
    final count = items.length;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          width: count * (showLabels ? 76.0 : 62.0) + 10,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x29000000),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              clipBehavior: Clip.antiAlias,
              child: BackdropFilter(
                enabled: glass,
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Material(
                  type: MaterialType.transparency,
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: glass ? (dark ? .68 : .72) : .98,
                      ),
                      border: Border.all(
                        color: glass
                            ? (dark ? Colors.white24 : Colors.white54)
                            : scheme.outlineVariant,
                        width: .8,
                      ),
                      gradient: glass
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color.alphaBlend(
                                  dark ? Colors.white10 : Colors.white24,
                                  scheme.surface.withValues(
                                    alpha: dark ? .72 : .76,
                                  ),
                                ),
                                scheme.surfaceContainerHigh.withValues(
                                  alpha: dark ? .66 : .71,
                                ),
                                scheme.primaryContainer.withValues(
                                  alpha: dark ? .54 : .78,
                                ),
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
                                    pageController.positions.length == 1 &&
                                        pageController.position.haveDimensions
                                    ? (pageController.page ??
                                          selectedIndex.toDouble())
                                    : selectedIndex.toDouble();
                                final page = rawPage.clamp(
                                  0.0,
                                  (count - 1).toDouble(),
                                );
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
                                          borderRadius: BorderRadius.circular(
                                            28,
                                          ),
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
                                                borderRadius:
                                                    BorderRadius.circular(28),
                                                onTap: () => onSelect(i),
                                                child: Center(
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Transform.scale(
                                                        scale:
                                                            1.12 -
                                                            0.12 *
                                                                (page - i)
                                                                    .abs()
                                                                    .clamp(
                                                                      0.0,
                                                                      1.0,
                                                                    ),
                                                        child: Icon(
                                                          i == activeIdx
                                                              ? items[i]
                                                                    .selectedIcon
                                                              : items[i].icon,
                                                          size: showLabels
                                                              ? 22
                                                              : 24,
                                                          color: i == activeIdx
                                                              ? scheme
                                                                    .onSecondaryContainer
                                                              : scheme
                                                                    .onSurfaceVariant,
                                                        ),
                                                      ),
                                                      if (showLabels) ...[
                                                        const SizedBox(
                                                          height: 2,
                                                        ),
                                                        Text(
                                                          items[i].label,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            fontWeight:
                                                                i == activeIdx
                                                                ? FontWeight
                                                                      .w700
                                                                : FontWeight
                                                                      .w500,
                                                            color:
                                                                i == activeIdx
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
            ),
          ),
        ),
      ),
    );
  }
}
