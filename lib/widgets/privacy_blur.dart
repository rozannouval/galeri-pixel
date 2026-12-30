import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../services/gallery_channel.dart';

/// Never render a full-resolution or animated frame behind a privacy blur.
/// Filter the low-resolution preview before it reaches the screen, including
/// the first frame. The full-screen version deliberately has no zoom gesture.
class PrivacyBlur extends StatelessWidget {
  const PrivacyBlur({
    super.key,
    required this.id,
    required this.backend,
    this.full = false,
  });
  final String id;
  final GalleryBackend backend;
  final bool full;

  @override
  Widget build(BuildContext context) {
    final radius = full ? 55.0 : 18.0;
    return Semantics(
      label: 'Foto diburamkan',
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ImageFiltered(
              imageFilter: ui.ImageFilter.blur(
                sigmaX: radius,
                sigmaY: radius,
                tileMode: TileMode.clamp,
              ),
              child: Image(
                key: ValueKey(id),
                image: GapixImageProvider(backend: backend, id: id, size: 128),
                fit: full ? BoxFit.contain : BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const ColoredBox(color: Color(0xff282830)),
              ),
            ),
            ColoredBox(
              color: Colors.black38,
              child: Center(
                child: Icon(
                  Icons.blur_on_rounded,
                  size: full ? 46 : 24,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// System share sheets and clipboard previews may show the original image.
Future<bool> confirmOriginalPreview(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Tampilkan foto asli?'),
        content: const Text(
          'Buram hanya berlaku di Gapix. Pratinjau Android dan aplikasi lain dapat menampilkan foto asli, termasuk saat layar direkam.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    ) ??
    false;
