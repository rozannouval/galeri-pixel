import 'package:material_ui/material_ui.dart';

import '../screens/home_screen.dart';
import '../screens/onboarding_screen.dart';
import '../services/gallery_channel.dart';
import '../state/app_settings.dart';
import 'gapix_logo.dart';

/// Root entry gate:
/// - First launch (`!settings.onboardingDone`): shows [OnboardingScreen] first (no splash before it).
/// - On completion or subsequent launches: mounts [HomeScreen] and plays the seamless
///   logo-to-navbar animated splash transition where the centered [GapixLogo] glides
///   directly into the top-left navbar logo slot beside "Gapix".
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
    duration: const Duration(milliseconds: 1120),
  );

  Rect? _targetRect;
  bool _splashStarted = false;
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_onSettings);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _splashDone = true);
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
        _controller.reset();
      }
    });
  }

  void _onOnboardingFinished() {
    if (!mounted) return;
    setState(() {
      _splashStarted = false;
      _splashDone = false;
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
      setState(() => _targetRect = offset & logoBox.size);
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
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            if (_splashDone) return child!;
            final reveal = Curves.easeOutCubic.transform(
              ((_controller.value - 0.48) / 0.44).clamp(0.0, 1.0),
            );
            final scale = 0.985 + 0.015 * reveal;
            return Opacity(
              opacity: reveal,
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: HomeScreen(
            backend: widget.backend,
            settings: widget.settings,
            checkUpdates: widget.checkUpdates,
            logoKey: _logoKey,
            hideNavbarLogo: !_splashDone,
          ),
        ),
        if (!_splashDone)
          IgnorePointer(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                const startSize = 112.0;
                final startRect = Rect.fromCenter(
                  center: Offset(size.width / 2, size.height / 2 - 18),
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
                      (t / 0.26).clamp(0.0, 1.0),
                    );
                    final flyT = Curves.easeInOutCubicEmphasized.transform(
                      ((t - 0.40) / 0.54).clamp(0.0, 1.0),
                    );
                    final backdropOpacity =
                        1.0 -
                        Curves.easeOutCubic.transform(
                          ((t - 0.50) / 0.44).clamp(0.0, 1.0),
                        );
                    final wordmarkOpacity = t < 0.36
                        ? Curves.easeOut.transform((t / 0.22).clamp(0.0, 1.0))
                        : 1.0 -
                              Curves.easeIn.transform(
                                ((t - 0.36) / 0.16).clamp(0.0, 1.0),
                              );
                    final rect =
                        Rect.lerp(startRect, endRect, flyT) ?? endRect;
                    final logoScale = t < 0.28 ? 0.80 + 0.20 * popIn : 1.0;

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        if (backdropOpacity > 0.005)
                          Opacity(
                            opacity: backdropOpacity,
                            child: ColoredBox(color: scheme.surface),
                          ),
                        if (wordmarkOpacity > 0.005)
                          Positioned(
                            top: startRect.bottom + 14,
                            left: 0,
                            right: 0,
                            child: Opacity(
                              opacity: wordmarkOpacity,
                              child: Text(
                                'Gapix',
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: scheme.onSurface,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.8,
                                    ),
                              ),
                            ),
                          ),
                        Positioned.fromRect(
                          rect: rect,
                          child: Transform.scale(
                            scale: logoScale,
                            child: FittedBox(
                              fit: BoxFit.contain,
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
