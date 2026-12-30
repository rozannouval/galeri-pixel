import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum VisualStyle { expressive, glass, forest }

enum SortMode { terbaru, terlama, nama, namaZ, terbesar, terkecil }

enum GroupMode { hari, minggu, bulan, tahun, tanpa }

enum GridSize { kecil, sedang, besar }

enum GridLayout { seragam, mosaik }

enum FolderViewMode { grid, daftar }

enum ShareNetworkMode { otomatis, wifi, hotspot }

extension GridLayoutLabel on GridLayout {
  String get label => switch (this) {
    GridLayout.seragam => 'Standar',
    GridLayout.mosaik => 'Sorotan',
  };
  String get description => switch (this) {
    GridLayout.seragam => 'Semua kotak berukuran sama',
    GridLayout.mosaik => '1 foto besar di antara beberapa item',
  };
}

extension FolderViewModeLabel on FolderViewMode {
  String get label => switch (this) {
    FolderViewMode.grid => 'Grid',
    FolderViewMode.daftar => 'Daftar',
  };
}

extension ShareNetworkModeLabel on ShareNetworkMode {
  String get label => switch (this) {
    ShareNetworkMode.otomatis => 'Otomatis (Wi-Fi / Hotspot)',
    ShareNetworkMode.wifi => 'Wi-Fi saja',
    ShareNetworkMode.hotspot => 'Hotspot HP saja',
  };
}

extension SortModeLabel on SortMode {
  String get label => switch (this) {
    SortMode.terbaru => 'Terbaru dulu',
    SortMode.terlama => 'Terlama dulu',
    SortMode.nama => 'Nama (A–Z)',
    SortMode.namaZ => 'Nama (Z–A)',
    SortMode.terbesar => 'Ukuran terbesar',
    SortMode.terkecil => 'Ukuran terkecil',
  };
  bool get byDate => this == SortMode.terbaru || this == SortMode.terlama;
}

extension GroupModeLabel on GroupMode {
  String get label => switch (this) {
    GroupMode.hari => 'Per hari',
    GroupMode.minggu => 'Per minggu',
    GroupMode.bulan => 'Per bulan',
    GroupMode.tahun => 'Per tahun',
    GroupMode.tanpa => 'Tanpa pengelompokan',
  };
}

extension GridSizeLabel on GridSize {
  String get label => switch (this) {
    GridSize.kecil => 'Kecil',
    GridSize.sedang => 'Sedang',
    GridSize.besar => 'Besar',
  };

  /// Target tile width in logical pixels.
  double get tileWidth => switch (this) {
    GridSize.kecil => 78,
    GridSize.sedang => 104,
    GridSize.besar => 144,
  };
}

/// All user preferences and favourites, persisted with shared_preferences.
class AppSettings extends ChangeNotifier {
  AppSettings(this._prefs) {
    themeMode = ThemeMode.values.byName(
      _prefs.getString('themeMode') ?? ThemeMode.dark.name,
    );
    style = _enum(VisualStyle.values, 'style', VisualStyle.expressive);
    navLabels = _prefs.getBool('navLabels') ?? false;
    dynamicColor = _prefs.getBool('dynamicColor') ?? true;
    gridSize = _enum(GridSize.values, 'gridSize', GridSize.sedang);
    gridLayout = _enum(GridLayout.values, 'gridLayout', GridLayout.seragam);
    folderView = _enum(FolderViewMode.values, 'folderView', FolderViewMode.grid);
    sort = _enum(SortMode.values, 'sort', SortMode.terbaru);
    group = _enum(GroupMode.values, 'group', GroupMode.hari);
    showDuration = _prefs.getBool('showDuration') ?? true;
    videoAutoplay = _prefs.getBool('videoAutoplay') ?? true;
    videoLoop = _prefs.getBool('videoLoop') ?? false;
    hostName = _prefs.getString('hostName') ?? defaultHost;
    mdns = _prefs.getBool('mdns') ?? true;
    port = _prefs.getInt('port') ?? 0;
    sessionMinutes = _prefs.getInt('sessionMinutes') ?? 120;
    manageDefault = _prefs.getBool('manageDefault') ?? false;
    networkMode = _enum(
      ShareNetworkMode.values,
      'networkMode',
      ShareNetworkMode.otomatis,
    );
    autoCheckUpdate = _prefs.getBool('autoCheckUpdate') ?? true;
    lastUpdateCheckMs = _prefs.getInt('lastUpdateCheckMs') ?? 0;
    updateEtag = _prefs.getString('updateEtag') ?? '';
    dismissedUpdateTag = _prefs.getString('dismissedUpdateTag') ?? '';
    lastSeenVersion = _prefs.getString('lastSeenVersion') ?? '';
    onboardingDone = _prefs.getBool('onboardingDone') ?? false;
    appLockEnabled = _prefs.getBool(_kAppLockEnabled) ?? false;
    favorites = (_prefs.getStringList('favorites') ?? const []).toSet();
    lockedIds = (_prefs.getStringList('lockedIds') ?? const []).toSet();
    customFolders = List<String>.from(
      _prefs.getStringList('customFolders') ?? const [],
    );
    _blurred = (_prefs.getStringList('blurredPhotos') ?? const []).toSet();
  }

  static const String defaultHost = 'gapix';
  static const String _kAppLockEnabled = 'appLockEnabled';

  static Future<AppSettings> load() async =>
      AppSettings(await SharedPreferences.getInstance());

  static final RegExp _hostPattern = RegExp(
    r'^[a-z0-9]([a-z0-9-]{0,30}[a-z0-9])?$',
  );
  static bool isValidHost(String value) => _hostPattern.hasMatch(value);
  static bool isValidPort(int value) => value >= 1024 && value <= 65535;

  final SharedPreferences _prefs;

  /// Bumped on every change so cached views can cheaply detect staleness.
  int revision = 0;

  bool get starSeen => _prefs.getBool('starSeen') ?? false;
  Future<void> hideStar() async {
    await _prefs.setBool('starSeen', true);
    _changed();
  }

  late ThemeMode themeMode;
  late VisualStyle style;
  late bool navLabels;
  late bool dynamicColor;

  void setStyle(VisualStyle value) {
    style = value;
    _prefs.setString('style', value.name);
    _changed();
  }

  void setNavLabels(bool value) {
    navLabels = value;
    _prefs.setBool('navLabels', value);
    _changed();
  }

  late GridSize gridSize;
  late GridLayout gridLayout;
  late FolderViewMode folderView;
  late SortMode sort;
  late GroupMode group;
  late bool showDuration;
  late bool videoAutoplay;
  late bool videoLoop;
  late String hostName;
  late bool mdns;
  late int port;
  late int sessionMinutes;
  late bool manageDefault;
  late ShareNetworkMode networkMode;
  late bool autoCheckUpdate;
  late int lastUpdateCheckMs;
  late String updateEtag;
  late String dismissedUpdateTag;
  late String lastSeenVersion;
  late bool onboardingDone;
  late bool appLockEnabled;
  late Set<String> favorites;
  late Set<String> lockedIds;
  late List<String> customFolders;

  T _enum<T extends Enum>(List<T> values, String key, T fallback) {
    final name = _prefs.getString(key);
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }

  void _changed() {
    revision++;
    notifyListeners();
  }

  void setThemeMode(ThemeMode v) {
    themeMode = v;
    _prefs.setString('themeMode', v.name);
    _changed();
  }

  void setDynamicColor(bool v) {
    dynamicColor = v;
    _prefs.setBool('dynamicColor', v);
    _changed();
  }

  void setGridSize(GridSize v) {
    gridSize = v;
    _prefs.setString('gridSize', v.name);
    _changed();
  }

  void setGridLayout(GridLayout v) {
    gridLayout = v;
    _prefs.setString('gridLayout', v.name);
    _changed();
  }

  void setFolderView(FolderViewMode v) {
    folderView = v;
    _prefs.setString('folderView', v.name);
    _changed();
  }

  void addCustomFolder(String path) {
    var normalized = path.trim();
    if (normalized.isEmpty) return;
    if (!normalized.endsWith('/')) normalized = '$normalized/';
    // Keep newest created/moved folder at the top so users immediately see it.
    customFolders = [
      normalized,
      ...customFolders.where((f) => f != normalized),
    ];
    _prefs.setStringList('customFolders', customFolders);
    _changed();
  }

  void removeCustomFolder(String path) {
    if (!customFolders.contains(path)) return;
    customFolders = customFolders.where((f) => f != path).toList();
    _prefs.setStringList('customFolders', customFolders);
    _changed();
  }

  void setSort(SortMode v) {
    sort = v;
    _prefs.setString('sort', v.name);
    _changed();
  }

  void setGroup(GroupMode v) {
    group = v;
    _prefs.setString('group', v.name);
    _changed();
  }

  void setShowDuration(bool v) {
    showDuration = v;
    _prefs.setBool('showDuration', v);
    _changed();
  }

  void setVideoAutoplay(bool v) {
    videoAutoplay = v;
    _prefs.setBool('videoAutoplay', v);
    _changed();
  }

  void setVideoLoop(bool v) {
    videoLoop = v;
    _prefs.setBool('videoLoop', v);
    _changed();
  }

  bool setHostName(String v) {
    final value = v.trim().toLowerCase();
    if (!isValidHost(value)) return false;
    hostName = value;
    _prefs.setString('hostName', value);
    _changed();
    return true;
  }

  void setMdns(bool v) {
    mdns = v;
    _prefs.setBool('mdns', v);
    _changed();
  }

  /// 0 means automatic (80, then 2026, then any free port).
  bool setPort(int v) {
    if (v != 0 && !isValidPort(v)) return false;
    port = v;
    _prefs.setInt('port', v);
    _changed();
    return true;
  }

  void setSessionMinutes(int v) {
    sessionMinutes = v;
    _prefs.setInt('sessionMinutes', v);
    _changed();
  }

  void setManageDefault(bool v) {
    manageDefault = v;
    _prefs.setBool('manageDefault', v);
    _changed();
  }

  void setNetworkMode(ShareNetworkMode v) {
    networkMode = v;
    _prefs.setString('networkMode', v.name);
    _changed();
  }

  void setAutoCheckUpdate(bool v) {
    autoCheckUpdate = v;
    _prefs.setBool('autoCheckUpdate', v);
    _changed();
  }

  void setUpdateCheckMeta({required int checkedAtMs, required String etag}) {
    lastUpdateCheckMs = checkedAtMs;
    updateEtag = etag;
    _prefs.setInt('lastUpdateCheckMs', checkedAtMs);
    _prefs.setString('updateEtag', etag);
  }

  void setDismissedUpdateTag(String tag) {
    dismissedUpdateTag = tag;
    _prefs.setString('dismissedUpdateTag', tag);
    _changed();
  }

  void markVersionSeen(String version) {
    lastSeenVersion = version;
    _prefs.setString('lastSeenVersion', version);
  }

  Future<void> setOnboardingDone(bool v) async {
    onboardingDone = v;
    await _prefs.setBool('onboardingDone', v);
    _changed();
  }

  void setAppLockEnabled(bool value) {
    if (appLockEnabled == value) return;
    appLockEnabled = value;
    _prefs.setBool(_kAppLockEnabled, value);
    _changed();
  }

  late Set<String> _blurred;
  bool isBlurred(String id) => _blurred.contains(id);

  // Store only MediaStore identifiers. The original file is never rewritten.
  void setBlurred(Iterable<String> ids, bool enabled) {
    if (enabled) {
      _blurred.addAll(ids);
    } else {
      _blurred.removeAll(ids);
    }
    _prefs.setStringList('blurredPhotos', _blurred.toList());
    notifyListeners();
  }

  bool isFavorite(String id) => favorites.contains(id);

  bool isLocked(String id) => lockedIds.contains(id);

  void setLocked(Iterable<String> ids, bool locked) {
    final next = {...lockedIds};
    if (locked) {
      next.addAll(ids);
    } else {
      next.removeAll(ids);
    }
    lockedIds = next;
    _prefs.setStringList('lockedIds', next.toList());
    _changed();
  }

  void setFavorites(Iterable<String> ids, bool value) {
    final next = {...favorites};
    if (value) {
      next.addAll(ids);
    } else {
      next.removeAll(ids);
    }
    favorites = next;
    _prefs.setStringList('favorites', next.toList());
    _changed();
  }

  void toggleFavorite(String id) => setFavorites([id], !favorites.contains(id));

  void clearFavorites() => setFavorites(favorites.toList(), false);

  Future<void> resetPreferences() async {
    final keepFavs = favorites.toList();
    final keepLocked = lockedIds.toList();
    final keepFolders = customFolders.toList();
    final keepSeen = lastSeenVersion;
    final keepStar = starSeen;
    final keepOnboarding = onboardingDone;
    final keepAppLock = appLockEnabled;
    await _prefs.clear();
    if (keepStar) await _prefs.setBool('starSeen', true);
    if (keepOnboarding) await _prefs.setBool('onboardingDone', true);
    if (keepAppLock) await _prefs.setBool(_kAppLockEnabled, true);
    await _prefs.setStringList('favorites', keepFavs);
    await _prefs.setStringList('lockedIds', keepLocked);
    await _prefs.setStringList('customFolders', keepFolders);
    await _prefs.setStringList('blurredPhotos', _blurred.toList());
    if (keepSeen.isNotEmpty) {
      await _prefs.setString('lastSeenVersion', keepSeen);
    }
    themeMode = ThemeMode.dark;
    style = VisualStyle.expressive;
    navLabels = false;
    dynamicColor = true;
    gridSize = GridSize.sedang;
    gridLayout = GridLayout.seragam;
    folderView = FolderViewMode.grid;
    sort = SortMode.terbaru;
    group = GroupMode.hari;
    showDuration = true;
    videoAutoplay = true;
    videoLoop = false;
    hostName = defaultHost;
    mdns = true;
    port = 0;
    sessionMinutes = 120;
    manageDefault = false;
    networkMode = ShareNetworkMode.otomatis;
    autoCheckUpdate = true;
    lastUpdateCheckMs = 0;
    updateEtag = '';
    dismissedUpdateTag = '';
    _changed();
  }
}
