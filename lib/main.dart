import 'package:dynamic_color/dynamic_color.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'widgets/glass.dart';
import 'widgets/splash_overlay.dart';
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
            ColorScheme? palette(
              Brightness brightness,
              ColorScheme? dynamicScheme,
            ) {
              if (settings.style == VisualStyle.expressive) {
                return settings.dynamicColor ? dynamicScheme : null;
              }
              if (settings.style == VisualStyle.glass) {
                final base = ColorScheme.fromSeed(
                  seedColor: const Color(0xFF1D5FD6),
                  brightness: brightness,
                );
                if (brightness == Brightness.light) {
                  return base.copyWith(
                    surface: const Color(0xFFE6EEF8),
                    surfaceContainerLowest: const Color(0xFFFFFFFF),
                    surfaceContainerLow: const Color(0xFFF2F6FC),
                    surfaceContainer: const Color(0xFFE9F0FA),
                    surfaceContainerHigh: const Color(0xFFDDE7F4),
                    surfaceContainerHighest: const Color(0xFFD1DEEE),
                    onSurface: const Color(0xFF0F172A),
                    onSurfaceVariant: const Color(0xFF334155),
                    outlineVariant: const Color(0xFFBDCCE0),
                  );
                }
                return base;
              }
              return ColorScheme.fromSeed(
                seedColor: const Color(0xff197453),
                brightness: brightness,
              );
            }

            return MaterialApp(
              title: 'Gapix',
              builder: (_, child) => GlassMode(
                enabled: settings.style == VisualStyle.glass,
                child: child!,
              ),
              debugShowCheckedModeBanner: false,
              themeMode: settings.themeMode,
              theme: GapixTheme.build(
                brightness: Brightness.light,
                dynamicScheme: palette(Brightness.light, lightDynamic),
              ),
              darkTheme: GapixTheme.build(
                brightness: Brightness.dark,
                dynamicScheme: palette(Brightness.dark, darkDynamic),
              ),
              home: GapixEntryGate(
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
