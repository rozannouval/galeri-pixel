import 'package:dynamic_color/dynamic_color.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/gallery_channel.dart';
import 'theme/gapix_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(GapixApp(backend: MethodChannelGalleryBackend()));
}

class GapixApp extends StatefulWidget {
  const GapixApp({super.key, required this.backend});

  final GalleryBackend backend;

  @override
  State<GapixApp> createState() => _GapixAppState();
}

class _GapixAppState extends State<GapixApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _cycleTheme() {
    setState(() {
      switch (_themeMode) {
        case ThemeMode.dark:
          _themeMode = ThemeMode.light;
        case ThemeMode.light:
          _themeMode = ThemeMode.system;
        case ThemeMode.system:
          _themeMode = ThemeMode.dark;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        return MaterialApp(
          title: 'Gapix',
          debugShowCheckedModeBanner: false,
          themeMode: _themeMode,
          theme: GapixTheme.build(
            brightness: Brightness.light,
            dynamicScheme: lightDynamic,
          ),
          darkTheme: GapixTheme.build(
            brightness: Brightness.dark,
            dynamicScheme: darkDynamic,
          ),
          home: HomeScreen(
            backend: widget.backend,
            themeMode: _themeMode,
            onCycleTheme: _cycleTheme,
          ),
        );
      },
    );
  }
}
