import 'package:material_ui/material_ui.dart';

/// Crisp GitHub Invertocat mark drawn offline via CustomPainter.
class GitHubMark extends StatelessWidget {
  const GitHubMark({super.key, this.size = 24, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? Theme.of(context).colorScheme.onSurface;
    return CustomPaint(
      size: Size.square(size),
      painter: _GitHubMarkPainter(resolved),
    );
  }
}

class _GitHubMarkPainter extends CustomPainter {
  const _GitHubMarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);
    final path = Path()
      ..moveTo(12, 1.5)
      ..cubicTo(6.19, 1.5, 1.5, 6.19, 1.5, 12)
      ..cubicTo(1.5, 16.64, 4.51, 20.56, 8.69, 21.96)
      ..cubicTo(9.21, 22.05, 9.41, 21.74, 9.41, 21.46)
      ..cubicTo(9.41, 21.22, 9.4, 20.55, 9.4, 19.67)
      ..cubicTo(6.48, 20.3, 5.86, 18.26, 5.86, 18.26)
      ..cubicTo(5.38, 17.04, 4.69, 16.72, 4.69, 16.72)
      ..cubicTo(3.74, 16.07, 4.76, 16.08, 4.76, 16.08)
      ..cubicTo(5.81, 16.16, 6.37, 17.16, 6.37, 17.16)
      ..cubicTo(7.3, 18.76, 8.82, 18.3, 9.43, 18.03)
      ..cubicTo(9.52, 17.35, 9.79, 16.89, 10.09, 16.63)
      ..cubicTo(7.75, 16.36, 5.29, 15.46, 5.29, 11.43)
      ..cubicTo(5.29, 10.28, 5.7, 9.34, 6.38, 8.61)
      ..cubicTo(6.27, 8.34, 5.91, 7.26, 6.49, 5.79)
      ..cubicTo(6.49, 5.79, 7.37, 5.51, 9.39, 6.87)
      ..cubicTo(10.23, 6.64, 11.12, 6.52, 12, 6.52)
      ..cubicTo(12.88, 6.52, 13.77, 6.64, 14.61, 6.87)
      ..cubicTo(16.63, 5.51, 17.51, 5.79, 17.51, 5.79)
      ..cubicTo(18.09, 7.26, 17.73, 8.34, 17.62, 8.61)
      ..cubicTo(18.3, 9.34, 18.71, 10.28, 18.71, 11.43)
      ..cubicTo(18.71, 15.47, 16.25, 16.36, 13.9, 16.62)
      ..cubicTo(14.28, 16.95, 14.61, 17.59, 14.61, 18.58)
      ..cubicTo(14.61, 20.0, 14.6, 21.14, 14.6, 21.46)
      ..cubicTo(14.6, 21.74, 14.79, 22.06, 15.32, 21.96)
      ..cubicTo(19.5, 20.56, 22.5, 16.64, 22.5, 12)
      ..cubicTo(22.5, 6.19, 17.81, 1.5, 12, 1.5)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GitHubMarkPainter old) => old.color != color;
}

/// Prominent, scrollable hero banner at the top of the main gallery tab that
/// blends seamlessly into the page background and scrolls away naturally.
class GitHubStarBanner extends StatelessWidget {
  const GitHubStarBanner({
    super.key,
    required this.onOpenGitHub,
    required this.onDismiss,
  });

  final VoidCallback onOpenGitHub;
  final VoidCallback onDismiss;

  /// Fixed height so [GalleryList]'s precomputed item extents remain exact.
  static const double bannerHeight = 176.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: bannerHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.primary.withValues(alpha: 0.09),
              Colors.transparent,
            ],
          ),
          border: Border(
            bottom: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.4),
              width: 0.8,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: GitHubMark(
                        size: 24,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Menikmati Gapix?',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Jika Anda menikmati aplikasi ini, berikan star di GitHub untuk mendukung pengembangan berikutnya.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.32,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup ajakan',
                    visualDensity: VisualDensity.compact,
                    onPressed: onDismiss,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.tertiaryContainer,
                    foregroundColor: scheme.onTertiaryContainer,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  onPressed: onOpenGitHub,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GitHubMark(size: 18, color: scheme.onTertiaryContainer),
                      const SizedBox(width: 8),
                      const Icon(Icons.star_rounded, size: 19),
                      const SizedBox(width: 6),
                      const Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Beri Star di GitHub',
                            maxLines: 1,
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
