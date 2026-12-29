import 'package:dynamic_color/dynamic_color.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/gallery_channel.dart';
import 'state/app_settings.dart';
import 'theme/gapix_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  final settings = await AppSettings.load();
  runApp(GapixApp(backend: MethodChannelGalleryBackend(), settings: settings));
}

class GapixApp extends StatelessWidget {
  const GapixApp({
    super.key,
    required this.backend,
    required this.settings,
    this.checkUpdates = true,
  });

  final GalleryBackend backend;
  final AppSettings settings;
  final bool checkUpdates;

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        return ListenableBuilder(
          listenable: settings,
          builder: (context, _) {
            final useDynamic = settings.dynamicColor;
            return MaterialApp(
              title: 'Gapix',
              debugShowCheckedModeBanner: false,
              themeMode: settings.themeMode,
              theme: GapixTheme.build(
                brightness: Brightness.light,
                dynamicScheme: useDynamic ? lightDynamic : null,
              ),
              darkTheme: GapixTheme.build(
                brightness: Brightness.dark,
                dynamicScheme: useDynamic ? darkDynamic : null,
              ),
              home: HomeScreen(
                backend: backend,
                settings: settings,
                checkUpdates: checkUpdates,
              ),
            );
          },
        );
      },
    );
  }
}
