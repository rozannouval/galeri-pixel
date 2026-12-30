import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/home_screen.dart';
import '../screens/onboarding_screen.dart';
import '../services/gallery_channel.dart';
import '../state/app_settings.dart';
import 'gapix_logo.dart';

/// Root entry gate:
/// - First launch (`!settings.onboardingDone`): shows [OnboardingScreen] first (no splash before it).
/// - On completion or subsequent launches: mounts [HomeScreen] ONCE permanently (no conditional
///   Opacity wrapper, preventing unmount/remount blink) and runs a smooth icon-only splash overlay
///   above it where [GapixLogo] glides onto the exact navbar logo position and crossfades cleanly.
/// - When `settings.appLockEnabled` is on, gates access behind biometric / device-lock auth.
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
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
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

  bool _appLocked = false;
  bool _authenticating = false;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.settings.addListener(_onSettings);
    _controller.addListener(() {
      final revealNow = _controller.value >= 0.84;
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
        if (_appLocked) _promptUnlock();
      }
    });
    if (widget.settings.onboardingDone) {
      _appLocked = widget.settings.appLockEnabled;
      if (_appLocked) _syncSecure(true);
      _scheduleSplashStart();
    }
  }

  void _syncSecure(bool locked) {
    widget.backend.setSecureScreen(locked).catchError((_) {});
  }

  @override
  void dispose() {
    _syncSecure(false);
    WidgetsBinding.instance.removeObserver(this);
    widget.settings.removeListener(_onSettings);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (!_authenticating &&
          widget.settings.onboardingDone &&
          widget.settings.appLockEnabled) {
        _pausedAt = DateTime.now();
      }
    } else if (state == AppLifecycleState.resumed) {
      final pausedAt = _pausedAt;
      _pausedAt = null;
      if (pausedAt != null &&
          !_authenticating &&
          widget.settings.onboardingDone &&
          widget.settings.appLockEnabled &&
          DateTime.now().difference(pausedAt) > const Duration(seconds: 10)) {
        if (mounted) {
          setState(() => _appLocked = true);
          _syncSecure(true);
          _promptUnlock();
        }
      }
    }
  }

  Future<void> _promptUnlock() async {
    if (_authenticating || !_appLocked || !mounted) return;
    setState(() => _authenticating = true);
    try {
      final ok = await widget.backend.authenticate(
        title: 'Buka Gapix',
        subtitle: 'Verifikasi identitas untuk masuk ke galeri',
      );
      if (ok && mounted) {
        setState(() => _appLocked = false);
        _syncSecure(false);
      }
    } on PlatformException {
      // Keep locked; user can tap "Buka Kunci" to retry.
    } finally {
      if (mounted) setState(() => _authenticating = false);
    }
  }

  void _onSettings() {
    if (!mounted) return;
    setState(() {
      if (!widget.settings.onboardingDone) {
        _splashStarted = false;
        _splashDone = false;
        _navbarRevealed = false;
        _appLocked = false;
        _targetRect = null;
        _controller.reset();
      } else if (!widget.settings.appLockEnabled) {
        _appLocked = false;
        _syncSecure(false);
      }
    });
  }

  void _onOnboardingFinished() {
    if (!mounted) return;
    setState(() {
      _splashStarted = false;
      _splashDone = false;
      _navbarRevealed = false;
      _appLocked = widget.settings.appLockEnabled;
      _syncSecure(_appLocked);
      _targetRect = null;
      _controller.reset();
    });
    _scheduleSplashStart();
  }

  void _scheduleSplashStart() {
    if (_splashStarted) return;
    _splashStarted = true;
    // Wait two frames so Android finishes delivering status-bar insets on warm resume.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _measureTarget();
        _controller.forward(from: 0);
      });
    });
  }

  Rect _resolveTargetRect(double topPad) {
    final fallback = Rect.fromLTWH(12, topPad + 10, 40, 40);
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final logoBox = _logoKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox != null &&
        logoBox != null &&
        logoBox.hasSize &&
        stackBox.hasSize) {
      final offset = logoBox.localToGlobal(Offset.zero, ancestor: stackBox);
      if (offset.dx.isFinite &&
          offset.dy.isFinite &&
          (topPad <= 0 || offset.dy >= topPad * 0.5)) {
        return offset & logoBox.size;
      }
    }
    return _targetRect ?? fallback;
  }

  void _measureTarget() {
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final logoBox = _logoKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox != null &&
        logoBox != null &&
        logoBox.hasSize &&
        stackBox.hasSize) {
      final offset = logoBox.localToGlobal(Offset.zero, ancestor: stackBox);
      if (mounted && offset.dx.isFinite && offset.dy.isFinite) {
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
    final textTheme = Theme.of(context).textTheme;
    final topPad = MediaQuery.paddingOf(context).top;

    return Stack(
      key: _stackKey,
      fit: StackFit.expand,
      children: [
        // HomeScreen stays permanently mounted at the exact same tree position with NO Opacity
        // wrapper so ending the splash never unmounts/remounts HomeScreenState.
        HomeScreen(
          backend: widget.backend,
          settings: widget.settings,
          checkUpdates: widget.checkUpdates,
          logoKey: _logoKey,
          hideNavbarLogo: !_navbarRevealed && !_appLocked,
        ),
        if (_appLocked)
          Positioned.fill(
            child: ColoredBox(
              color: scheme.surface,
              child: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const GapixLogo(size: 84),
                        const SizedBox(height: 22),
                        Text(
                          'Gapix Terkunci',
                          textAlign: TextAlign.center,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Verifikasi biometrik atau kunci layar untuk membuka galeri Anda.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 26),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 50),
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                          ),
                          onPressed: _authenticating ? null : _promptUnlock,
                          icon: const Icon(Icons.fingerprint_rounded),
                          label: const Text('Buka Kunci'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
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
                final endRect = _appLocked
                    ? Rect.fromCenter(
                        center: Offset(size.width / 2, size.height / 2 - 58),
                        width: 84,
                        height: 84,
                      )
                    : _resolveTargetRect(topPad);

                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final t = _controller.value;
                    final liveEnd = _appLocked
                        ? endRect
                        : _resolveTargetRect(topPad);
                    final popIn = Curves.easeOutBack.transform(
                      (t / 0.24).clamp(0.0, 1.0).toDouble(),
                    );
                    final flyT = Curves.easeInOutCubicEmphasized.transform(
                      ((t - 0.30) / 0.56).clamp(0.0, 1.0).toDouble(),
                    );
                    final bgOpacity =
                        1.0 -
                        Curves.easeOutCubic.transform(
                          ((t - 0.30) / 0.54).clamp(0.0, 1.0).toDouble(),
                        );
                    final logoCrossfade = t >= 0.84
                        ? 1.0 - ((t - 0.84) / 0.16).clamp(0.0, 1.0).toDouble()
                        : 1.0;
                    final rect =
                        Rect.lerp(startRect, liveEnd, flyT) ?? liveEnd;
                    final logoScale = t < 0.26 ? 0.84 + 0.16 * popIn : 1.0;

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        if (bgOpacity > 0.005)
                          Opacity(
                            opacity: bgOpacity,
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
