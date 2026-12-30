import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_release.dart';
import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../services/update_checker.dart';
import '../state/app_settings.dart';
import '../widgets/gapix_logo.dart';
import '../widgets/github_star_banner.dart';
import '../widgets/glass.dart';
import '../widgets/whats_new_sheet.dart';
import 'legal_screen.dart';
import 'vault_screen.dart';

/// Clean, uncluttered Material 3 Expressive Settings Hub.
/// Each category opens a focused detail sub-page so users never feel overwhelmed.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.backend,
    required this.sessionActive,
  });

  final AppSettings settings;
  final GalleryBackend backend;
  final bool sessionActive;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AppSettings get s => widget.settings;

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  AppInfo _info = const AppInfo();
  bool _checkingUpdate = false;

  @override
  void initState() {
    super.initState();
    widget.backend
        .appInfo()
        .then((v) {
          if (mounted) setState(() => _info = v);
        })
        .catchError((_) {});
  }

  Future<void> _checkUpdateManual() async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    try {
      final info = await UpdateChecker.check(settings: s, force: true);
      if (!mounted) return;
      if (info == null) {
        _showToast(context, 'Gapix sudah versi terbaru ($kAppVersion).');
      } else {
        final open = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            icon: const Icon(Icons.system_update_rounded),
            title: Text('Pembaruan ${info.version} tersedia'),
            content: const Text(
              'Versi baru tersedia di GitHub Releases. Pembaruan tidak wajib. '
              'Buka halaman unduhan sekarang?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Nanti'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Buka GitHub'),
              ),
            ],
          ),
        );
        if (open == true) {
          await widget.backend.openUrl(info.url);
        }
      }
    } catch (_) {
      if (mounted) {
        _showToast(
          context,
          'Tidak dapat terhubung. Periksa koneksi internet Anda.',
        );
      }
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget category(IconData icon, String title, Widget page) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _open(page),
    );
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
        title: const Text('Pengaturan'),
      ),
      body: GlassBackdrop(
        child: ListenableBuilder(
          listenable: s,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              GlassPanel(
                child: Column(
                  children: [
                    category(
                      Icons.palette_outlined,
                      'Tampilan',
                      _AppearancePage(settings: s),
                    ),
                    category(
                      Icons.photo_library_outlined,
                      'Galeri',
                      _GalleryMediaPage(settings: s),
                    ),
                    category(
                      Icons.shield_outlined,
                      'Keamanan',
                      _SecurityPage(settings: s, backend: widget.backend),
                    ),
                    category(
                      Icons.wifi_tethering_rounded,
                      'Share Live',
                      _ShareLivePage(
                        settings: s,
                        sessionActive: widget.sessionActive,
                      ),
                    ),
                    category(
                      Icons.admin_panel_settings_outlined,
                      'Izin & Penyimpanan',
                      _PermissionsStoragePage(backend: widget.backend),
                    ),
                  ],
                ),
              ),
              _Section(
                title: 'Tentang Gapix',
                children: [
                  ListTile(
                    leading: const Icon(Icons.share_outlined),
                    title: const Text('Bagikan aplikasi'),
                    onTap: () => widget.backend.shareApp(
                      'Unduh Gapix untuk Android: $kRepoUrl/releases/latest',
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      await widget.backend.openUrl(kRepoUrl);
                      await s.hideStar();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: GitHubMark(
                                size: 22,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Suka menggunakan Gapix?',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.star_rounded,
                                      size: 18,
                                      color: scheme.tertiary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Kunjungi GitHub & beri bintang untuk mendukung Gapix',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.open_in_new_rounded, size: 18),
                        ],
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Kebijakan Privasi'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _open(
                      const LegalDocumentScreen(kind: LegalDocKind.privacy),
                    ),
                  ),
                ],
              ),
              _Section(
                title: 'Aplikasi',
                children: [
                  ListTile(
                    leading: const GapixLogo(size: 32),
                    title: const Text('Gapix'),
                    trailing: Text(
                      'v${_info.version.isEmpty ? kAppVersion : _info.version}',
                    ),
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: 'Gapix',
                      applicationVersion: '$kAppVersion (build $kAppBuild)',
                      applicationLegalese: kCopyrightLine,
                      children: [
                        if (_info.device.isNotEmpty)
                          Text('${_info.device} · Android ${_info.android}'),
                      ],
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Cek pembaruan otomatis'),

                    value: s.autoCheckUpdate,
                    onChanged: s.setAutoCheckUpdate,
                  ),
                  ListTile(
                    leading: const Icon(Icons.system_update_rounded),
                    title: const Text('Periksa pembaruan sekarang'),
                    trailing: _checkingUpdate
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.chevron_right_rounded),
                    onTap: _checkUpdateManual,
                  ),
                  ListTile(
                    leading: const Icon(Icons.new_releases_outlined),
                    title: const Text('Catatan rilis (Yang baru)'),
                    onTap: () => showWhatsNewSheet(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.explore_outlined),
                    title: const Text('Tampilkan panduan awal'),

                    onTap: () async {
                      await s.setOnboardingDone(false);
                      if (context.mounted) {
                        Navigator.of(context).popUntil((r) => r.isFirst);
                      }
                    },
                  ),
                ],
              ),
              _Section(
                title: 'Legal & Lisensi',
                children: [
                  ListTile(
                    leading: const Icon(Icons.gavel_rounded),
                    title: const Text('Syarat & Ketentuan'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const LegalDocumentScreen(kind: LegalDocKind.terms),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Lisensi sumber terbuka'),
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: 'Gapix',
                      applicationVersion: _info.version.isEmpty
                          ? kAppVersion
                          : _info.version,
                    ),
                  ),
                ],
              ),
              _Section(
                title: 'Pengaturan Lanjutan',
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.restart_alt_rounded,
                      color: scheme.error,
                    ),
                    title: Text(
                      'Atur ulang pengaturan',
                      style: TextStyle(color: scheme.error),
                    ),
                    subtitle: const Text('Favorit & Brankas tetap tersimpan'),
                    onTap: () => _confirmAction(
                      context,
                      'Atur ulang pengaturan?',
                      'Semua pengaturan kembali ke bawaan.',
                      'Atur ulang',
                      () async {
                        await s.resetPreferences();
                        if (context.mounted) {
                          _showToast(context, 'Pengaturan diatur ulang.');
                        }
                      },
                    ),
                  ),
                ],
              ),
              Center(
                child: Text(
                  kCopyrightLine,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Shared helpers ----------

void _showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<T?> _pickOption<T>(
  BuildContext context,
  String title,
  List<(T, String)> options,
  T current,
) {
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(title, style: Theme.of(ctx).textTheme.titleLarge),
            ),
          ),
          for (final o in options)
            ListTile(
              title: Text(o.$2),
              trailing: o.$1 == current
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => Navigator.pop(ctx, o.$1),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

Future<void> _confirmAction(
  BuildContext context,
  String title,
  String body,
  String action,
  VoidCallback onYes,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(action),
        ),
      ],
    ),
  );
  if (ok == true) onYes();
}

// ---------- 1. Tampilan ----------

class _AppearancePage extends StatelessWidget {
  const _AppearancePage({required this.settings});
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final s = settings;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
        title: const Text('Tampilan'),
      ),
      body: GlassBackdrop(
        child: ListenableBuilder(
          listenable: s,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _Section(
                title: 'Tema & Gaya',
                children: [
                  _Block(
                    title: 'Tema',
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('Sistem'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Terang'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Gelap'),
                        ),
                      ],
                      selected: {s.themeMode},
                      onSelectionChanged: (v) => s.setThemeMode(v.first),
                    ),
                  ),
                  _Block(
                    title: 'Gaya tampilan',
                    child: SegmentedButton<VisualStyle>(
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      segments: const [
                        ButtonSegment(
                          value: VisualStyle.expressive,
                          label: Text('Expressive'),
                        ),
                        ButtonSegment(
                          value: VisualStyle.glass,
                          label: Text(
                            'Liquid Glass',
                            textAlign: TextAlign.center,
                          ),
                        ),
                        ButtonSegment(
                          value: VisualStyle.forest,
                          label: Text('Hutan'),
                        ),
                      ],
                      selected: {s.style},
                      onSelectionChanged: (v) => s.setStyle(v.first),
                    ),
                  ),
                  if (s.style == VisualStyle.expressive)
                    SwitchListTile(
                      title: const Text('Warna dinamis'),
                      subtitle: const Text(
                        'Ikuti warna wallpaper (Android 12 ke atas)',
                      ),
                      value: s.dynamicColor,
                      onChanged: s.setDynamicColor,
                    ),
                ],
              ),
              _Section(
                title: 'Tata Letak',
                children: [
                  SwitchListTile(
                    title: const Text('Label navigasi bawah'),
                    subtitle: const Text('Tampilkan nama di bawah ikon'),
                    value: s.navLabels,
                    onChanged: s.setNavLabels,
                  ),
                  _Block(
                    title: 'Ukuran grid foto',
                    child: SegmentedButton<GridSize>(
                      showSelectedIcon: false,
                      segments: [
                        for (final g in GridSize.values)
                          ButtonSegment(value: g, label: Text(g.label)),
                      ],
                      selected: {s.gridSize},
                      onSelectionChanged: (v) => s.setGridSize(v.first),
                    ),
                  ),
                  _Block(
                    title: 'Tata letak grid',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<GridLayout>(
                            showSelectedIcon: false,
                            segments: [
                              for (final l in GridLayout.values)
                                ButtonSegment(value: l, label: Text(l.label)),
                            ],
                            selected: {s.gridLayout},
                            onSelectionChanged: (v) =>
                                s.setGridLayout(v.first),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.gridLayout.description,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  _Block(
                    title: 'Tampilan folder',
                    child: SegmentedButton<FolderViewMode>(
                      showSelectedIcon: false,
                      segments: [
                        for (final m in FolderViewMode.values)
                          ButtonSegment(
                            value: m,
                            icon: Icon(
                              m == FolderViewMode.grid
                                  ? Icons.grid_view_rounded
                                  : Icons.view_list_rounded,
                              size: 18,
                            ),
                            label: Text(m.label),
                          ),
                      ],
                      selected: {s.folderView},
                      onSelectionChanged: (v) => s.setFolderView(v.first),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Tampilkan durasi video'),
                    subtitle: const Text('Lencana durasi di pojok kotak video'),
                    value: s.showDuration,
                    onChanged: s.setShowDuration,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- 2. Galeri & Media ----------

class _GalleryMediaPage extends StatelessWidget {
  const _GalleryMediaPage({required this.settings});
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final s = settings;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
        title: const Text('Galeri & Media'),
      ),
      body: GlassBackdrop(
        child: ListenableBuilder(
          listenable: s,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _Section(
                title: 'Galeri',
                children: [
                  ListTile(
                    title: const Text('Urutan'),
                    subtitle: Text(s.sort.label),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () async {
                      final v = await _pickOption<SortMode>(context, 'Urutan', [
                        for (final o in SortMode.values) (o, o.label),
                      ], s.sort);
                      if (v != null) s.setSort(v);
                    },
                  ),
                  ListTile(
                    title: const Text('Pengelompokan tanggal'),
                    subtitle: Text(
                      s.sort.byDate
                          ? s.group.label
                          : '${s.group.label} (hanya untuk urutan tanggal)',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () async {
                      final v = await _pickOption<GroupMode>(
                        context,
                        'Pengelompokan tanggal',
                        [for (final o in GroupMode.values) (o, o.label)],
                        s.group,
                      );
                      if (v != null) s.setGroup(v);
                    },
                  ),
                  ListTile(
                    title: const Text('Favorit'),
                    subtitle: Text(
                      '${s.favorites.length} item · tersimpan di aplikasi ini',
                    ),
                    trailing: TextButton(
                      onPressed: s.favorites.isEmpty
                          ? null
                          : () => _confirmAction(
                              context,
                              'Hapus semua favorit?',
                              'Foto dan video tidak dihapus, hanya tanda favoritnya.',
                              'Hapus tanda',
                              s.clearFavorites,
                            ),
                      child: const Text('Kosongkan'),
                    ),
                  ),
                ],
              ),
              _Section(
                title: 'Pemutar video',
                children: [
                  SwitchListTile(
                    title: const Text('Putar otomatis'),
                    subtitle: const Text('Mulai memutar saat video dibuka'),
                    value: s.videoAutoplay,
                    onChanged: s.setVideoAutoplay,
                  ),
                  SwitchListTile(
                    title: const Text('Ulangi video'),
                    subtitle: const Text('Putar ulang otomatis hingga selesai'),
                    value: s.videoLoop,
                    onChanged: s.setVideoLoop,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- 3. Keamanan & Brankas ----------

class _SecurityPage extends StatelessWidget {
  const _SecurityPage({required this.settings, required this.backend});
  final AppSettings settings;
  final GalleryBackend backend;

  Future<void> _openVault(BuildContext context) async {
    try {
      final can = await backend.canAuthenticate();
      if (!can) {
        if (context.mounted) {
          _showToast(
            context,
            'Aktifkan kunci layar atau biometrik di Pengaturan HP terlebih dahulu.',
          );
        }
        return;
      }
      final ok = await backend.authenticate(
        title: 'Buka Brankas Terkunci',
        subtitle: 'Gunakan sidik jari, wajah, atau kunci perangkat Anda',
      );
      if (!ok || !context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VaultScreen(backend: backend, settings: settings),
        ),
      );
    } on PlatformException catch (e) {
      if (context.mounted) {
        _showToast(context, e.message ?? 'Autentikasi gagal.');
      }
    }
  }

  Future<void> _unlockAll(BuildContext context) async {
    if (settings.lockedIds.isEmpty) return;
    try {
      final ok = await backend.authenticate(
        title: 'Buka kunci semua media',
        subtitle: 'Konfirmasi identitas untuk mengembalikan semua item',
      );
      if (!ok || !context.mounted) return;
      settings.setLocked(settings.lockedIds.toList(), false);
      _showToast(context, 'Semua media dikembalikan ke galeri.');
    } on PlatformException catch (e) {
      if (context.mounted) {
        _showToast(context, e.message ?? 'Autentikasi gagal.');
      }
    }
  }

  Future<void> _toggleAppLock(BuildContext context, bool next) async {
    try {
      final can = await backend.canAuthenticate();
      if (!can) {
        if (context.mounted) {
          _showToast(
            context,
            'Aktifkan kunci layar atau biometrik di Pengaturan HP terlebih dahulu.',
          );
        }
        return;
      }
      final ok = await backend.authenticate(
        title: next ? 'Aktifkan kunci aplikasi' : 'Nonaktifkan kunci aplikasi',
        subtitle: 'Verifikasi identitas untuk mengubah kunci galeri',
      );
      if (!ok || !context.mounted) return;
      settings.setAppLockEnabled(next);
      _showToast(
        context,
        next
            ? 'Kunci aplikasi diaktifkan.'
            : 'Kunci aplikasi dinonaktifkan.',
      );
    } on PlatformException catch (e) {
      if (context.mounted) {
        _showToast(context, e.message ?? 'Autentikasi gagal.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
        title: const Text('Keamanan & Brankas'),
      ),
      body: GlassBackdrop(
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _Section(
                title: 'Kunci Aplikasi',
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.fingerprint_rounded),
                    title: const Text('Kunci galeri saat dibuka'),
                    subtitle: const Text(
                      'Minta biometrik atau kunci perangkat setiap kali membuka Gapix',
                    ),
                    value: settings.appLockEnabled,
                    onChanged: (next) => _toggleAppLock(context, next),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GlassPanel(
                radius: 22,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.fingerprint_rounded,
                              color: scheme.onPrimaryContainer,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Brankas Media Sensitif',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${settings.lockedIds.length} item disembunyikan dari galeri & Share Live',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _openVault(context),
                          icon: const Icon(Icons.lock_open_rounded),
                          label: const Text('Buka Brankas'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Kontrol & Informasi',
                children: [
                  ListTile(
                    leading: const Icon(Icons.lock_reset_rounded),
                    title: const Text('Buka kunci semua media'),
                    subtitle: const Text(
                      'Kembalikan seluruh item brankas ke galeri utama',
                    ),
                    enabled: settings.lockedIds.isNotEmpty,
                    onTap: () => _unlockAll(context),
                  ),
                  const ListTile(
                    leading: Icon(Icons.tips_and_updates_outlined),
                    title: Text('Cara mengunci media'),
                    subtitle: Text(
                      'Pilih foto/video di galeri → ketuk ikon gembok di bar bawah, '
                      'atau buka menu ⋮ di penampil media → "Kunci di Brankas".',
                    ),
                  ),
                  const ListTile(
                    leading: Icon(Icons.shield_outlined),
                    title: Text('Keamanan Share Live'),
                    subtitle: Text(
                      'Sesi memakai HTTP tanpa enkripsi. Gunakan hanya di Wi-Fi pribadi '
                      'atau Hotspot Anda dan hentikan sesi setelah selesai.',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- 4. Share Live ----------

class _ShareLivePage extends StatelessWidget {
  const _ShareLivePage({required this.settings, required this.sessionActive});
  final AppSettings settings;
  final bool sessionActive;

  String _minutesLabel(int m) => m < 60 ? '$m menit' : '${m ~/ 60} jam';

  Future<void> _editHost(BuildContext context) async {
    final s = settings;
    final controller = TextEditingController(text: s.hostName);
    String? error;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Nama domain'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                autocorrect: false,
                decoration: InputDecoration(
                  suffixText: '.local',
                  errorText: error,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setLocal(() => error = null),
              ),
              const SizedBox(height: 12),
              Text(
                'Huruf kecil, angka, dan tanda hubung (1–32 karakter). '
                'Alamat di browser menjadi http://nama.local',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, AppSettings.defaultHost),
              child: const Text('Setel ulang'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final v = controller.text.trim().toLowerCase();
                if (!AppSettings.isValidHost(v)) {
                  setLocal(() => error = 'Nama tidak valid');
                  return;
                }
                Navigator.pop(ctx, v);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (result != null && s.setHostName(result) && context.mounted) {
      _showToast(context, 'Domain: http://${s.hostName}.local');
    }
  }

  Future<void> _editPort(BuildContext context) async {
    final s = settings;
    final controller = TextEditingController(
      text: s.port == 0 ? '' : '${s.port}',
    );
    String? error;
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Port server'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: 'Kosong = otomatis',
                  errorText: error,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setLocal(() => error = null),
              ),
              const SizedBox(height: 12),
              Text(
                'Otomatis mencoba port 80, lalu 2026. Port kustom harus 1024–65535. '
                'Jika port sedang dipakai, Gapix memilih port lain.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final text = controller.text.trim();
                final v = text.isEmpty ? 0 : int.tryParse(text) ?? -1;
                if (v != 0 && !AppSettings.isValidPort(v)) {
                  setLocal(() => error = 'Gunakan 1024–65535');
                  return;
                }
                Navigator.pop(ctx, v);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (result != null) s.setPort(result);
  }

  @override
  Widget build(BuildContext context) {
    final s = settings;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
        title: const Text('Share Live'),
      ),
      body: GlassBackdrop(
        child: ListenableBuilder(
          listenable: s,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _Section(
                title: 'Koneksi & Alamat',
                children: [
                  ListTile(
                    leading: const Icon(Icons.router_outlined),
                    title: const Text('Mode jaringan'),
                    subtitle: Text(s.networkMode.label),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () async {
                      final v = await _pickOption<ShareNetworkMode>(
                        context,
                        'Mode jaringan',
                        [for (final m in ShareNetworkMode.values) (m, m.label)],
                        s.networkMode,
                      );
                      if (v != null) s.setNetworkMode(v);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.language_rounded),
                    title: const Text('Nama domain'),
                    subtitle: Text('http://${s.hostName}.local'),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => _editHost(context),
                  ),
                  SwitchListTile(
                    title: const Text('Umumkan nama .local (mDNS)'),
                    subtitle: const Text(
                      'Matikan jika jaringan tidak mendukung; gunakan alamat IP atau QR.',
                    ),
                    value: s.mdns,
                    onChanged: s.setMdns,
                  ),
                  ListTile(
                    leading: const Icon(Icons.settings_ethernet_rounded),
                    title: const Text('Port'),
                    subtitle: Text(
                      s.port == 0 ? 'Otomatis (80, lalu 2026)' : '${s.port}',
                    ),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => _editPort(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.timer_outlined),
                    title: const Text('Durasi sesi'),
                    subtitle: Text(_minutesLabel(s.sessionMinutes)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () async {
                      final v = await _pickOption<int>(context, 'Durasi sesi', [
                        for (final m in const [30, 60, 120, 240, 480])
                          (m, _minutesLabel(m)),
                      ], s.sessionMinutes);
                      if (v != null) s.setSessionMinutes(v);
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Mode kelola sebagai bawaan'),
                    subtitle: const Text(
                      'Izinkan unggah, salin, pindah, dan hapus dari browser',
                    ),
                    value: s.manageDefault,
                    onChanged: s.setManageDefault,
                  ),
                  if (sessionActive)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Text(
                        'Sesi sedang aktif. Perubahan berlaku pada sesi berikutnya.',
                        style: TextStyle(color: scheme.tertiary),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- 5. Izin & Penyimpanan ----------

class _PermissionsStoragePage extends StatefulWidget {
  const _PermissionsStoragePage({required this.backend});
  final GalleryBackend backend;

  @override
  State<_PermissionsStoragePage> createState() =>
      _PermissionsStoragePageState();
}

class _PermissionsStoragePageState extends State<_PermissionsStoragePage>
    with WidgetsBindingObserver {
  AppPermissions _perms = const AppPermissions();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPerms();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPerms();
  }

  Future<void> _refreshPerms() async {
    try {
      final p = await widget.backend.permissionStatus();
      if (mounted) setState(() => _perms = p);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
        title: const Text('Izin & Penyimpanan'),
      ),
      body: GlassBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _Section(
              title: 'Izin',
              children: [
                _PermissionTile(
                  icon: Icons.photo_library_outlined,
                  title: 'Foto dan video',
                  status: !_perms.allowed
                      ? 'Ditolak'
                      : _perms.full
                      ? 'Akses penuh'
                      : 'Akses terbatas',
                  granted: _perms.full,
                  onTap: () => widget.backend.requestPermission(kind: 'media'),
                ),
                _PermissionTile(
                  icon: Icons.place_outlined,
                  title: 'Lokasi foto (GPS di detail)',
                  status: _perms.location ? 'Diizinkan' : 'Belum diizinkan',
                  granted: _perms.location,
                  onTap: () =>
                      widget.backend.requestPermission(kind: 'location'),
                ),
                _PermissionTile(
                  icon: Icons.notifications_outlined,
                  title: 'Notifikasi sesi Wi-Fi',
                  status: _perms.notifications
                      ? 'Diizinkan'
                      : 'Belum diizinkan',
                  granted: _perms.notifications,
                  onTap: () =>
                      widget.backend.requestPermission(kind: 'notifications'),
                ),
              ],
            ),
            _Section(
              title: 'Penyimpanan',
              children: [
                ListTile(
                  leading: const Icon(Icons.cleaning_services_outlined),
                  title: const Text('Bersihkan cache thumbnail'),
                  subtitle: const Text('Foto asli tidak terpengaruh'),
                  onTap: () async {
                    PaintingBinding.instance.imageCache.clear();
                    PaintingBinding.instance.imageCache.clearLiveImages();
                    final freed = await widget.backend.clearCache();
                    if (context.mounted) {
                      _showToast(
                        context,
                        'Cache dibersihkan (${(freed / 1048576).toStringAsFixed(1)} MB).',
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
            child: Text(
              title,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: scheme.primary),
            ),
          ),
          GlassPanel(child: Column(children: children)),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: child),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.status,
    required this.granted,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String status;
  final bool granted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(
        status,
        style: TextStyle(color: granted ? scheme.primary : scheme.error),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
