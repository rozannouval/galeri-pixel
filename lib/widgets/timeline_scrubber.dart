import 'package:material_ui/material_ui.dart';

/// Right-edge fast scroller. Dragging uses finger deltas (not absolute
/// positions) so the handle never jitters while the list moves underneath it.
class TimelineScrubber extends StatefulWidget {
  const TimelineScrubber({
    super.key,
    required this.controller,
    required this.labelForOffset,
  });

  final ScrollController controller;
  final String Function(double offset) labelForOffset;

  @override
  State<TimelineScrubber> createState() => _TimelineScrubberState();
}

class _TimelineScrubberState extends State<TimelineScrubber> {
  static const double _thumbHeight = 52;
  double _fraction = 0;
  bool _dragging = false;
  bool _visible = false;
  bool _syncQueued = false;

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
    if (!mounted || !widget.controller.hasClients) return;
    final pos = widget.controller.position;
    final max = pos.maxScrollExtent;
    final show = max > 240;
    final next = _dragging
        ? _fraction
        : (max > 0 ? (pos.pixels / max).clamp(0.0, 1.0) : 0.0);
    if (show != _visible || (next - _fraction).abs() > 0.001) {
      setState(() {
        _visible = show;
        _fraction = next;
      });
    }
  }

  void _drag(double dy, double trackHeight) {
    if (!widget.controller.hasClients) return;
    final usable = (trackHeight - _thumbHeight).clamp(1.0, double.infinity);
    final f = (_fraction + dy / usable).clamp(0.0, 1.0);
    setState(() => _fraction = f);
    widget.controller.jumpTo(f * widget.controller.position.maxScrollExtent);
  }

  @override
  Widget build(BuildContext context) {
    // Content can change without any scroll event (filter, sort, resize).
    if (!_syncQueued) {
      _syncQueued = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _syncQueued = false;
        _syncFromScroll();
      });
    }
    if (!_visible) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final trackHeight = constraints.maxHeight;
        if (trackHeight <= _thumbHeight + 16) return const SizedBox.shrink();
        final top = _fraction * (trackHeight - _thumbHeight);
        final maxExtent = widget.controller.hasClients
            ? widget.controller.position.maxScrollExtent
            : 0.0;
        final label = _dragging ? widget.labelForOffset(_fraction * maxExtent) : '';

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: 0,
              top: top,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: (_) => setState(() => _dragging = true),
                onVerticalDragUpdate: (d) => _drag(d.delta.dy, trackHeight),
                onVerticalDragEnd: (_) => setState(() => _dragging = false),
                onVerticalDragCancel: () => setState(() => _dragging = false),
                child: SizedBox(
                  width: 36,
                  height: _thumbHeight,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      curve: Curves.easeOutCubic,
                      width: _dragging ? 24 : 10,
                      height: _thumbHeight,
                      decoration: BoxDecoration(
                        color: _dragging
                            ? scheme.tertiary
                            : scheme.primary.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_dragging && label.isNotEmpty)
              Positioned(
                right: 38,
                top: top.clamp(4.0, trackHeight - 52),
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
