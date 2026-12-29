import 'package:material_ui/material_ui.dart';

class TimelineScrubber extends StatefulWidget {
  const TimelineScrubber({
    super.key,
    required this.controller,
    required this.labelForFraction,
  });

  final ScrollController controller;
  final String Function(double fraction) labelForFraction;

  @override
  State<TimelineScrubber> createState() => _TimelineScrubberState();
}

class _TimelineScrubberState extends State<TimelineScrubber> {
  static const double _thumbHeight = 52;
  double _fraction = 0;
  bool _dragging = false;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncFromScroll);
  }

  @override
  void didUpdateWidget(TimelineScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncFromScroll);
      widget.controller.addListener(_syncFromScroll);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncFromScroll);
    super.dispose();
  }

  void _syncFromScroll() {
    if (_dragging || !widget.controller.hasClients) return;
    final pos = widget.controller.position;
    final max = pos.maxScrollExtent;
    final show = max > 120;
    final next = max > 0 ? (pos.pixels / max).clamp(0.0, 1.0) : 0.0;
    if (show != _visible || (next - _fraction).abs() > 0.002) {
      setState(() {
        _visible = show;
        _fraction = next;
      });
    }
  }

  void _jumpTo(double localY, double trackHeight) {
    if (!widget.controller.hasClients) return;
    final usable = (trackHeight - _thumbHeight).clamp(1.0, double.infinity);
    final f = ((localY - _thumbHeight * 0.5) / usable).clamp(0.0, 1.0);
    setState(() {
      _fraction = f;
    });
    widget.controller.jumpTo(f * widget.controller.position.maxScrollExtent);
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible && !_dragging) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final trackHeight = constraints.maxHeight;
        if (trackHeight <= _thumbHeight + 16) return const SizedBox.shrink();
        final top = _fraction * (trackHeight - _thumbHeight);
        final label = _dragging ? widget.labelForFraction(_fraction) : '';

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: 0,
              top: top,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: (d) {
                  setState(() => _dragging = true);
                  _jumpTo(top + d.localPosition.dy, trackHeight);
                },
                onVerticalDragUpdate: (d) {
                  _jumpTo(top + d.localPosition.dy, trackHeight);
                },
                onVerticalDragEnd: (_) => setState(() => _dragging = false),
                onVerticalDragCancel: () => setState(() => _dragging = false),
                child: SizedBox(
                  width: 36,
                  height: _thumbHeight,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      curve: Curves.easeOutCubic,
                      width: _dragging ? 24 : 12,
                      height: _thumbHeight,
                      decoration: BoxDecoration(
                        color: _dragging ? scheme.tertiary : scheme.primary,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: _dragging ? 0.28 : 0.16,
                            ),
                            blurRadius: _dragging ? 10 : 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_dragging && label.isNotEmpty)
              Positioned(
                right: 36,
                top: (top + 2).clamp(4.0, trackHeight - 52),
                child: IgnorePointer(
                  child: Material(
                    elevation: 4,
                    color: scheme.tertiary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(6),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: scheme.onTertiary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
