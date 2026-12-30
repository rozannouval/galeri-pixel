import 'package:material_ui/material_ui.dart';

import '../constants/app_release.dart';
import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../state/app_settings.dart';
import '../widgets/github_star_banner.dart';
import '../widgets/glass.dart';
import '../widgets/onboarding_art.dart';

/// 5-step expressive onboarding shown only on first launch (`!settings.onboardingDone`).
/// - Slide 1: Welcome
/// - Slide 2: Mandatory Photo & Video permission (blocks advancing until granted)
/// - Slide 3: Notification permission request & status
/// - Slide 4: Share Live introduction
/// - Slide 5: Ready + GitHub Star callout (no "(Opsional)" label, no "Lewati" button)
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
  bool _autoAskedSlide2 = false;
  bool _autoAskedSlide3 = false;
  bool _starred = false;

  static const int _pageCount = 5;

  bool get _blockedByPermission => _page == 1 && !_perms.allowed;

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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat meminta izin. Coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _requestingPerm = false);
    }
  }

  Future<void> _askNotificationPermission() async {
    if (_requestingPerm || _perms.notifications) return;
    setState(() => _requestingPerm = true);
    try {
      await widget.backend.requestPermission(kind: 'notifications');
      await _checkPerms();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat meminta izin notifikasi. Coba lagi.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _requestingPerm = false);
    }
  }

  void _onPageChanged(int i) {
    setState(() => _page = i);
    if (i == 1 && !_perms.allowed && !_autoAskedSlide2) {
      _autoAskedSlide2 = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _page == 1 && !_perms.allowed) {
          _askMediaPermission();
        }
      });
    } else if (i == 2 && !_perms.notifications && !_autoAskedSlide3) {
      _autoAskedSlide3 = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _page == 2 && !_perms.notifications) {
          _askNotificationPermission();
        }
      });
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
    if (!_perms.allowed) {
      _pageController.animateToPage(
        1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
      return;
    }
    if (widget.settings.lastSeenVersion.isEmpty) {
      widget.settings.markVersionSeen(kAppVersion);
    }
    await widget.settings.setOnboardingDone(true);
    widget.onFinished();
  }

  void _next() {
    if (_blockedByPermission) {
      _askMediaPermission();
      return;
    }
    if (_page < _pageCount - 1) {
      _pageController.animateToPage(
        _page + 1,
        duration: const Duration(milliseconds: 380),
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
              // Expressive segmented step bar (no Skip / "Lewati" button).
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          for (var i = 0; i < _pageCount; i++)
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 280),
                                height: 5,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(99),
                                  color: i <= _page
                                      ? scheme.primary
                                      : scheme.outlineVariant.withValues(
                                          alpha: 0.5,
                                        ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '${_page + 1} / $_pageCount',
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: _blockedByPermission
                      ? const NeverScrollableScrollPhysics()
                      : const PageScrollPhysics(),
                  onPageChanged: _onPageChanged,
                  children: [
                    const _ExpressiveSlide(
                      art: WelcomeEmblemStage(),
                      eyebrow: 'GALERI PIXEL LOKAL',
                      title: 'Selamat Datang di Gapix',
                      body:
                          'Ruang foto dan video bergaya Material 3 Expressive yang cepat, '
                          'indah, dan sepenuhnya privat di perangkat Anda.',
                    ),
                    _ExpressiveSlide(
                      art: GalleryMorphStage(granted: _perms.allowed),
                      eyebrow: 'IZIN WAJIB',
                      title: 'Kelola Foto & Video dengan Mudah',
                      body:
                          'Rapikan linimasa, folder, kolase, serta editor foto dan video. '
                          'Izinkan akses foto dan video untuk melanjutkan.',
                      extra: Padding(
                        padding: const EdgeInsets.only(top: 16),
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
                                          : scheme.error,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        _perms.full
                                            ? 'Akses penuh foto & video aktif'
                                            : _perms.allowed
                                            ? 'Akses media terbatas aktif'
                                            : 'Akses foto & video wajib diizinkan',
                                        textAlign: TextAlign.center,
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                FilledButton.tonalIcon(
                                  onPressed: _requestingPerm || _perms.full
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
                    _ExpressiveSlide(
                      art: NotificationStage(granted: _perms.notifications),
                      eyebrow: 'NOTIFIKASI',
                      title: 'Tetap Terinformasi dengan Notifikasi',
                      body:
                          'Aktifkan izin notifikasi agar status Share Live, proses penyimpanan, '
                          'dan info pembaruan Gapix selalu tampil dengan jelas.',
                      extra: Padding(
                        padding: const EdgeInsets.only(top: 16),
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
                                      _perms.notifications
                                          ? Icons.notifications_active_rounded
                                          : Icons.notifications_outlined,
                                      color: _perms.notifications
                                          ? scheme.primary
                                          : scheme.onSurfaceVariant,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        _perms.notifications
                                            ? 'Notifikasi aktif'
                                            : 'Izinkan notifikasi agar tidak ketinggalan info',
                                        textAlign: TextAlign.center,
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                FilledButton.tonalIcon(
                                  onPressed:
                                      _requestingPerm || _perms.notifications
                                      ? null
                                      : _askNotificationPermission,
                                  icon: Icon(
                                    _perms.notifications
                                        ? Icons.check_rounded
                                        : Icons.notifications_active_outlined,
                                  ),
                                  label: Text(
                                    _perms.notifications
                                        ? 'Notifikasi aktif'
                                        : 'Izinkan Notifikasi',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const _ExpressiveSlide(
                      art: ShareLiveWaveStage(),
                      eyebrow: 'SHARE LIVE',
                      title: 'Berbagi Cepat tanpa Kabel',
                      body:
                          'Buka, unduh, atau rapikan galeri dari laptop lewat Wi-Fi pribadi '
                          'atau Hotspot HP tanpa internet — cukup pindai QR dan masukkan PIN 4 digit.',
                    ),
                    _ExpressiveSlide(
                      art: const CelebrationStage(),
                      eyebrow: 'SIAP DIGUNAKAN',
                      title: 'Selamat Menikmati Gapix!',
                      body:
                          'Karya independen oleh $kAuthorName. '
                          'Semua fitur utama siap dipakai sekarang.',
                      extra: Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: GlassPanel(
                          radius: 22,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                            child: Column(
                              children: [
                                Text(
                                  'Suka dengan proyek ini?',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 10),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_page > 0)
                      TextButton(onPressed: _back, child: const Text('Kembali'))
                    else
                      const SizedBox(width: 1),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 50),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                        ),
                        onPressed: _next,
                        icon: Icon(
                          _blockedByPermission
                              ? Icons.photo_library_outlined
                              : _page == _pageCount - 1
                              ? Icons.arrow_forward_rounded
                              : Icons.navigate_next_rounded,
                        ),
                        label: Text(
                          _blockedByPermission
                              ? 'Izinkan Akses Media'
                              : _page == _pageCount - 1
                              ? 'Mulai Jelajahi'
                              : 'Lanjut',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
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

class _ExpressiveSlide extends StatelessWidget {
  const _ExpressiveSlide({
    required this.art,
    required this.eyebrow,
    required this.title,
    required this.body,
    this.extra,
  });

  final Widget art;
  final String eyebrow;
  final String title;
  final String body;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              art,
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  eyebrow,
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 10),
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
