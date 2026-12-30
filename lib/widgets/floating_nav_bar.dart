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
              boxShadow: glass && !dark
                  ? const [
                      BoxShadow(
                        color: Color(0x140F172A),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Color(0x0A0F172A),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : const [
                      BoxShadow(
                        color: Color(0x2E000000),
                        blurRadius: 22,
                        offset: Offset(0, 6),
                      ),
                    ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              clipBehavior: Clip.antiAlias,
              child: BackdropFilter(
                enabled: glass,
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Material(
                  type: MaterialType.transparency,
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: glass
                          ? null
                          : scheme.surfaceContainerHigh.withValues(alpha: .96),
                      border: glass
                          ? Border.all(
                              color: dark
                                  ? const Color(0x2EFFFFFF)
                                  : const Color(0x1A0F172A),
                              width: .9,
                            )
                          : null,
                      gradient: glass
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: dark
                                  ? [
                                      Color.alphaBlend(
                                        Colors.white10,
                                        scheme.surface.withValues(alpha: .72),
                                      ),
                                      scheme.surfaceContainerHigh.withValues(
                                        alpha: .66,
                                      ),
                                    ]
                                  : const [
                                      Color(0xE8FFFFFF),
                                      Color(0xC6FFFFFF),
                                      Color(0xD8F2F6FB),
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
                                          color: glass && !dark
                                              ? scheme.primary.withValues(
                                                  alpha: 0.12,
                                                )
                                              : scheme.secondaryContainer,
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
