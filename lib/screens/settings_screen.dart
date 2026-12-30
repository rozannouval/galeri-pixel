import '../widgets/glass.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_release.dart';
import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../services/update_checker.dart';
import '../state/app_settings.dart';
import '../widgets/gapix_logo.dart';
import '../widgets/whats_new_sheet.dart';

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

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  AppPermissions _perms = const AppPermissions();
  AppInfo _info = const AppInfo();

  bool _checkingUpdate = false;

  Future<void> _checkUpdateManual() async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    try {
      final info = await UpdateChecker.check(settings: s, force: true);
      if (!mounted) return;
      if (info == null) {
        _toast('Gapix sudah versi terbaru ($kAppVersion).');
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
        _toast('Tidak dapat terhubung. Periksa koneksi internet Anda.');
      }
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }

  AppSettings get s => widget.settings;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPerms();
    widget.backend
        .appInfo()
        .then((v) {
          if (mounted) setState(() => _info = v);
        })
        .catchError((_) {});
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

  void _toast(String m) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  Future<T?> _pick<T>(String title, List<(T, String)> options, T current) {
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

  Future<void> _editHost() async {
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
    if (result != null && s.setHostName(result)) {
      _toast('Domain: http://${s.hostName}.local');
    }
  }

  Future<void> _editPort() async {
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

  Future<void> _confirm(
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

  String _minutesLabel(int m) => m < 60 ? '$m menit' : '${m ~/ 60} jam';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
        title: const Text('Pengaturan'),
      ),
      body: GlassBackdrop(
        child: ListenableBuilder(
          listenable: s,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                _Section(
                  title: 'Tampilan',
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
                    SwitchListTile(
                      title: const Text('Label navigasi bawah'),
                      subtitle: const Text('Tampilkan nama di bawah ikon'),
                      value: s.navLabels,
                      onChanged: s.setNavLabels,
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
                    SwitchListTile(
                      title: const Text('Tampilkan durasi video'),
                      subtitle: const Text(
                        'Lencana durasi di pojok kotak video',
                      ),
                      value: s.showDuration,
                      onChanged: s.setShowDuration,
                    ),
                  ],
                ),
                _Section(
                  title: 'Galeri',
                  children: [
                    ListTile(
                      title: const Text('Urutan'),
                      subtitle: Text(s.sort.label),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        final v = await _pick<SortMode>('Urutan', [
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
                        final v = await _pick<GroupMode>(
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
                            : () => _confirm(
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
                      subtitle: const Text(
                        'Putar ulang otomatis hingga selesai',
                      ),
                      value: s.videoLoop,
                      onChanged: s.setVideoLoop,
                    ),
                  ],
                ),
                _Section(
                  title: 'Share Live',
                  children: [
                    ListTile(
                      leading: const Icon(Icons.router_outlined),
                      title: const Text('Mode jaringan'),
                      subtitle: Text(s.networkMode.label),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        final v = await _pick<ShareNetworkMode>(
                          'Mode jaringan',
                          [
                            for (final m in ShareNetworkMode.values)
                              (m, m.label),
                          ],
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
                      onTap: _editHost,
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
                      onTap: _editPort,
                    ),
                    ListTile(
                      leading: const Icon(Icons.timer_outlined),
                      title: const Text('Durasi sesi'),
                      subtitle: Text(_minutesLabel(s.sessionMinutes)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        final v = await _pick<int>('Durasi sesi', [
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
                    if (widget.sessionActive)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: Text(
                          'Sesi sedang aktif. Perubahan berlaku pada sesi berikutnya.',
                          style: TextStyle(color: scheme.tertiary),
                        ),
                      ),
                  ],
                ),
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
                      onTap: () =>
                          widget.backend.requestPermission(kind: 'media'),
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
                      onTap: () => widget.backend.requestPermission(
                        kind: 'notifications',
                      ),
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
                        _toast(
                          'Cache dibersihkan (${(freed / 1048576).toStringAsFixed(1)} MB).',
                        );
                      },
                    ),
                  ],
                ),
                _Section(
                  title: 'Tentang',
                  children: [
                    ListTile(
                      leading: const GapixLogo(size: 40),
                      title: const Text('Gapix'),
                      subtitle: Text(
                        'Versi ${_info.version.isEmpty ? kAppVersion : _info.version}'
                        '${_info.build > 0 ? " (build ${_info.build})" : ""}\n'
                        '${_info.device}${_info.android.isEmpty ? "" : " · Android ${_info.android}"}',
                      ),
                      isThreeLine: true,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Material(
                        color: scheme.tertiaryContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(18),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: Icon(
                            Icons.star_rounded,
                            color: scheme.onTertiaryContainer,
                          ),
                          title: Text(
                            'Suka menggunakan Gapix?',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.onTertiaryContainer,
                            ),
                          ),
                          subtitle: Text(
                            'Beri bintang di GitHub untuk mendukung pengembangan',
                            style: TextStyle(color: scheme.onTertiaryContainer),
                          ),
                          trailing: Icon(
                            Icons.open_in_new_rounded,
                            size: 18,
                            color: scheme.onTertiaryContainer,
                          ),
                          onTap: () async {
                            await widget.backend.openUrl(kRepoUrl);
                            await s.hideStar();
                          },
                        ),
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('Cek pembaruan otomatis'),
                      subtitle: const Text(
                        'Maksimal 1× sehari bila terhubung internet (opsional, aplikasi tetap jalan offline)',
                      ),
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
                      subtitle: const Text('Ulangi pengenalan & izin media'),
                      onTap: () async {
                        await s.setOnboardingDone(false);
                        if (context.mounted) {
                          Navigator.of(context).popUntil((r) => r.isFirst);
                        }
                      },
                    ),
                    const ListTile(
                      leading: Icon(Icons.copyright_rounded),
                      title: Text(kAuthorName),
                      subtitle: Text(kCopyrightLine),
                    ),
                    const ListTile(
                      leading: Icon(Icons.shield_outlined),
                      title: Text('Keamanan Share Live'),
                      subtitle: Text(
                        'Sesi memakai HTTP tanpa enkripsi. Gunakan hanya di Wi-Fi pribadi '
                        'atau Hotspot Anda dan hentikan sesi setelah selesai.',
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
                    ListTile(
                      leading: Icon(
                        Icons.restart_alt_rounded,
                        color: scheme.error,
                      ),
                      title: Text(
                        'Atur ulang pengaturan',
                        style: TextStyle(color: scheme.error),
                      ),
                      subtitle: const Text('Favorit tetap tersimpan'),
                      onTap: () => _confirm(
                        'Atur ulang pengaturan?',
                        'Semua pengaturan kembali ke bawaan.',
                        'Atur ulang',
                        () async {
                          await s.resetPreferences();
                          _toast('Pengaturan diatur ulang.');
                        },
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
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
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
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
      trailing: FilledButton.tonal(
        onPressed: onTap,
        child: Text(granted ? 'Kelola' : 'Izinkan'),
      ),
    );
  }
}
