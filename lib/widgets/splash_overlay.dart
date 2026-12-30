import 'package:material_ui/material_ui.dart';

import '../screens/home_screen.dart';
import '../screens/onboarding_screen.dart';
import '../services/gallery_channel.dart';
import '../state/app_settings.dart';
import 'gapix_logo.dart';

/// Root entry gate:
/// - First launch (`!settings.onboardingDone`): shows [OnboardingScreen] first (no splash before it).
/// - On completion or subsequent launches: mounts [HomeScreen] at fixed 1.0 scale and runs a
///   seamless icon-only splash transition where [GapixLogo] glides smoothly onto the exact
///   navbar logo position and crossfades with zero jump or flicker.
class GapixEntryGate extends StatefulWidget {
  const GapixEntryGate({
    super.key,
    required this.backend,
    required this.settings,
    this.checkUpdates = true,
  });

  final GalleryBackend backend;
  final AppSettings settings;
  final bool checkUpdates;

  @override
  State<GapixEntryGate> createState() => _GapixEntryGateState();
}

class _GapixEntryGateState extends State<GapixEntryGate>
    with SingleTickerProviderStateMixin {
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _logoKey = GlobalKey();

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 960),
  );

  Rect? _targetRect;
  bool _splashStarted = false;
  bool _splashDone = false;
  bool _navbarRevealed = false;

  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_onSettings);
    _controller.addListener(() {
      final revealNow = _controller.value >= 0.90;
      if (revealNow != _navbarRevealed && mounted) {
        setState(() => _navbarRevealed = revealNow);
      }
    });
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _navbarRevealed = true;
          _splashDone = true;
        });
      }
    });
    if (widget.settings.onboardingDone) {
      _scheduleSplashStart();
    }
  }

  @override
  void dispose() {
    widget.settings.removeListener(_onSettings);
    _controller.dispose();
    super.dispose();
  }

  void _onSettings() {
    if (!mounted) return;
    setState(() {
      if (!widget.settings.onboardingDone) {
        _splashStarted = false;
        _splashDone = false;
        _navbarRevealed = false;
        _targetRect = null;
        _controller.reset();
      }
    });
  }

  void _onOnboardingFinished() {
    if (!mounted) return;
    setState(() {
      _splashStarted = false;
      _splashDone = false;
      _navbarRevealed = false;
      _targetRect = null;
      _controller.reset();
    });
    _scheduleSplashStart();
  }

  void _scheduleSplashStart() {
    if (_splashStarted) return;
    _splashStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _measureTarget();
      _controller.forward(from: 0);
    });
  }

  void _measureTarget() {
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final logoBox = _logoKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox != null &&
        logoBox != null &&
        logoBox.hasSize &&
        stackBox.hasSize) {
      final offset = logoBox.localToGlobal(Offset.zero, ancestor: stackBox);
      if (mounted) {
        setState(() => _targetRect = offset & logoBox.size);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.settings.onboardingDone) {
      return OnboardingScreen(
        backend: widget.backend,
        settings: widget.settings,
        onFinished: _onOnboardingFinished,
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final topPad = MediaQuery.paddingOf(context).top;

    return Stack(
      key: _stackKey,
      fit: StackFit.expand,
      children: [
        // Keep HomeScreen at fixed 1.0 layout scale so navbar logo RenderBox coordinates never shift.
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            if (_splashDone) return child!;
            final reveal = Curves.easeOutCubic.transform(
              ((_controller.value - 0.42) / 0.46).clamp(0.0, 1.0),
            );
            return Opacity(opacity: reveal, child: child);
          },
          child: HomeScreen(
            backend: widget.backend,
            settings: widget.settings,
            checkUpdates: widget.checkUpdates,
            logoKey: _logoKey,
            hideNavbarLogo: !_navbarRevealed,
          ),
        ),
        if (!_splashDone)
          IgnorePointer(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                const startSize = 112.0;
                final startRect = Rect.fromCenter(
                  center: Offset(size.width / 2, size.height / 2),
                  width: startSize,
                  height: startSize,
                );
                final endRect =
                    _targetRect ?? Rect.fromLTWH(12, topPad + 8, 42, 42);

                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final t = _controller.value;
                    final popIn = Curves.easeOutBack.transform(
                      (t / 0.24).clamp(0.0, 1.0),
                    );
                    final flyT = Curves.easeInOutCubicEmphasized.transform(
                      ((t - 0.34) / 0.56).clamp(0.0, 1.0),
                    );
                    final backdropOpacity =
                        1.0 -
                        Curves.easeOutCubic.transform(
                          ((t - 0.42) / 0.46).clamp(0.0, 1.0),
                        );
                    final logoCrossfade = t >= 0.90
                        ? 1.0 - ((t - 0.90) / 0.10).clamp(0.0, 1.0)
                        : 1.0;
                    final rect =
                        Rect.lerp(startRect, endRect, flyT) ?? endRect;
                    final logoScale = t < 0.26 ? 0.84 + 0.16 * popIn : 1.0;

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        if (backdropOpacity > 0.005)
                          Opacity(
                            opacity: backdropOpacity,
                            child: ColoredBox(color: scheme.surface),
                          ),
                        Positioned.fromRect(
                          rect: rect,
                          child: Opacity(
                            opacity: logoCrossfade,
                            child: Transform.scale(
                              scale: logoScale,
                              child: GapixLogo(size: rect.shortestSide),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}
