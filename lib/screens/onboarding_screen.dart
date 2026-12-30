import 'package:material_ui/material_ui.dart';

import '../constants/app_release.dart';
import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../state/app_settings.dart';
import '../widgets/gapix_logo.dart';
import '../widgets/github_star_banner.dart';
import '../widgets/glass.dart';

/// 4-step first-launch onboarding experience shown ONLY before `settings.onboardingDone` is true.
/// Once finished, transitions cleanly into the app's animated splash-to-navbar reveal.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.backend,
    required this.settings,
    required this.onFinished,
  });

  final GalleryBackend backend;
  final AppSettings settings;
  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with WidgetsBindingObserver {
  final PageController _pageController = PageController();
  int _page = 0;
  AppPermissions _perms = const AppPermissions();
  bool _requestingPerm = false;
  bool _starred = false;

  static const int _pageCount = 4;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPerms();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkPerms();
  }

  Future<void> _checkPerms() async {
    try {
      final p = await widget.backend.permissionStatus();
      if (mounted) setState(() => _perms = p);
    } catch (_) {}
  }

  Future<void> _askMediaPermission() async {
    if (_requestingPerm) return;
    setState(() => _requestingPerm = true);
    try {
      await widget.backend.requestPermission(kind: 'media');
      await _checkPerms();
    } catch (_) {
    } finally {
      if (mounted) setState(() => _requestingPerm = false);
    }
  }

  Future<void> _openGitHub() async {
    try {
      await widget.backend.openUrl(kRepoUrl);
      if (mounted) setState(() => _starred = true);
      await widget.settings.hideStar();
    } catch (_) {}
  }

  Future<void> _finish() async {
    if (widget.settings.lastSeenVersion.isEmpty) {
      widget.settings.markVersionSeen(kAppVersion);
    }
    await widget.settings.setOnboardingDone(true);
    widget.onFinished();
  }

  void _next() {
    if (_page < _pageCount - 1) {
      _pageController.animateToPage(
        _page + 1,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeInOutCubicEmphasized,
      );
    } else {
      _finish();
    }
  }

  void _back() {
    if (_page > 0) {
      _pageController.animateToPage(
        _page - 1,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: GlassBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              // Top bar with subtle skip action
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: [
                    Text(
                      '${_page + 1} / $_pageCount',
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (_page < _pageCount - 1)
                      TextButton(
                        onPressed: _finish,
                        child: const Text('Lewati'),
                      )
                    else
                      const SizedBox(height: 40),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    _SlideShell(
                      visual: Container(
                        width: 148,
                        height: 148,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              scheme.primaryContainer.withValues(alpha: 0.9),
                              scheme.primaryContainer.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                        child: const Center(child: GapixLogo(size: 112)),
                      ),
                      title: 'Selamat Datang di Gapix',
                      body:
                          'Galeri foto dan video bergaya Material 3 Expressive yang cepat, modern, '
                          'dan sepenuhnya privat di perangkat Anda.',
                    ),
                    _SlideShell(
                      visual: _FeatureBadge(
                        icon: Icons.photo_library_rounded,
                        secondaryIcon: Icons.auto_fix_high_rounded,
                        scheme: scheme,
                      ),
                      title: 'Kelola Foto & Video dengan Mudah',
                      body:
                          'Jelajahi linimasa, folder, kolase, serta editor foto dan video mandiri. '
                          'Izinkan akses media agar koleksi Anda dapat tampil di Gapix.',
                      extra: Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: GlassPanel(
                          radius: 22,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _perms.allowed
                                          ? Icons.verified_rounded
                                          : Icons.lock_open_rounded,
                                      color: _perms.allowed
                                          ? scheme.primary
                                          : scheme.onSurfaceVariant,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        _perms.full
                                            ? 'Akses penuh foto & video aktif'
                                            : _perms.allowed
                                            ? 'Akses media terbatas aktif'
                                            : 'Akses foto & video diperlukan',
                                        textAlign: TextAlign.center,
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                FilledButton.tonalIcon(
                                  onPressed: _requestingPerm
                                      ? null
                                      : _askMediaPermission,
                                  icon: Icon(
                                    _perms.full
                                        ? Icons.check_rounded
                                        : Icons.photo_library_outlined,
                                  ),
                                  label: Text(
                                    _perms.full
                                        ? 'Izin sudah diberikan'
                                        : _perms.allowed
                                        ? 'Atur izin penuh'
                                        : 'Izinkan Akses Foto & Video',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    _SlideShell(
                      visual: _FeatureBadge(
                        icon: Icons.wifi_tethering_rounded,
                        secondaryIcon: Icons.laptop_rounded,
                        scheme: scheme,
                      ),
                      title: 'Berbagi Cepat lewat Share Live',
                      body:
                          'Buka, unduh, atau rapikan galeri dari laptop melalui Wi-Fi yang sama '
                          'atau Hotspot HP tanpa internet — cukup pindai QR dan masukkan PIN 4 digit.',
                      extra: Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: const [
                            Chip(
                              avatar: Icon(Icons.wifi_off_rounded, size: 16),
                              label: Text('Tanpa kuota'),
                            ),
                            Chip(
                              avatar: Icon(Icons.pin_outlined, size: 16),
                              label: Text('PIN 4 digit'),
                            ),
                            Chip(
                              avatar: Icon(Icons.qr_code_2_rounded, size: 16),
                              label: Text('QR instan'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _SlideShell(
                      visual: _FeatureBadge(
                        icon: Icons.celebration_rounded,
                        secondaryIcon: Icons.star_rounded,
                        scheme: scheme,
                      ),
                      title: 'Selamat Menikmati Gapix!',
                      body:
                          'Semua sudah siap. Karya independen oleh $kAuthorName — '
                          'selamat menjelajahi dan mengabadikan momen terbaik Anda.',
                      extra: Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: GlassPanel(
                          radius: 22,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                            child: Column(
                              children: [
                                Text(
                                  'Suka dengan proyek ini? (Opsional)',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Anda dapat memberikan star di GitHub untuk mendukung pengembangan Gapix.',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 44),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                    ),
                                  ),
                                  onPressed: _openGitHub,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GitHubMark(
                                        size: 18,
                                        color: scheme.onSurface,
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        _starred
                                            ? Icons.star_rounded
                                            : Icons.star_outline_rounded,
                                        size: 19,
                                        color: scheme.primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          _starred
                                              ? 'Terima kasih!'
                                              : 'Beri Star di GitHub',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Indicators + navigation buttons
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _pageCount; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeInOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _page == i ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _page == i
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_page > 0)
                          TextButton(
                            onPressed: _back,
                            child: const Text('Kembali'),
                          )
                        else
                          const SizedBox(width: 1),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                            ),
                            onPressed: _next,
                            icon: Icon(
                              _page == _pageCount - 1
                                  ? Icons.arrow_forward_rounded
                                  : Icons.navigate_next_rounded,
                            ),
                            label: Text(
                              _page == _pageCount - 1
                                  ? 'Mulai Jelajahi'
                                  : 'Lanjut',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideShell extends StatelessWidget {
  const _SlideShell({
    required this.visual,
    required this.title,
    required this.body,
    this.extra,
  });

  final Widget visual;
  final String title;
  final String body;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              visual,
              const SizedBox(height: 28),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                body,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              ?extra,
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureBadge extends StatelessWidget {
  const _FeatureBadge({
    required this.icon,
    required this.secondaryIcon,
    required this.scheme,
  });

  final IconData icon;
  final IconData secondaryIcon;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      height: 148,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 124,
            height: 124,
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(36),
            ),
            child: Icon(icon, size: 58, color: scheme.onPrimaryContainer),
          ),
          Positioned(
            right: 6,
            bottom: 8,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.surface, width: 3),
              ),
              child: Icon(
                secondaryIcon,
                size: 24,
                color: scheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
