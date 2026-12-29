import 'dart:math' as math;

enum FilterPreset {
  asli,
  vivid,
  hangat,
  sejuk,
  bw,
  dramatis,
  vintage,
  sinematik,
}

extension FilterPresetLabel on FilterPreset {
  String get label => switch (this) {
        FilterPreset.asli => 'Asli',
        FilterPreset.vivid => 'Hidup',
        FilterPreset.hangat => 'Hangat',
        FilterPreset.sejuk => 'Sejuk',
        FilterPreset.bw => 'Hitam putih',
        FilterPreset.dramatis => 'Dramatis',
        FilterPreset.vintage => 'Vintage',
        FilterPreset.sinematik => 'Sinematik',
      };
}

/// Pure 4x5 RGBA color matrix helper matching both Flutter [ColorFilter.matrix]
/// and Android [android.graphics.ColorMatrix].
class PhotoColorMatrix {
  const PhotoColorMatrix._();

  static List<double> identity() => <double>[
        1, 0, 0, 0, 0, //
        0, 1, 0, 0, 0, //
        0, 0, 1, 0, 0, //
        0, 0, 0, 1, 0, //
      ];

  /// Multiplies two 4x5 affine RGBA color matrices (result = a * b).
  static List<double> multiply(List<double> a, List<double> b) {
    final out = List<double>.filled(20, 0.0);
    for (var r = 0; r < 4; r++) {
      final ri = r * 5;
      for (var c = 0; c < 4; c++) {
        out[ri + c] = a[ri + 0] * b[0 + c] +
            a[ri + 1] * b[5 + c] +
            a[ri + 2] * b[10 + c] +
            a[ri + 3] * b[15 + c];
      }
      out[ri + 4] = a[ri + 0] * b[4] +
          a[ri + 1] * b[9] +
          a[ri + 2] * b[14] +
          a[ri + 3] * b[19] +
          a[ri + 4];
    }
    return out;
  }

  static List<double> brightnessMatrix(double v) {
    // v in [-1, 1] -> shift in [-85, 85]
    final shift = v * 85.0;
    return <double>[
      1, 0, 0, 0, shift, //
      0, 1, 0, 0, shift, //
      0, 0, 1, 0, shift, //
      0, 0, 0, 1, 0, //
    ];
  }

  static List<double> contrastMatrix(double v) {
    // v in [-1, 1] -> scale in [0.4, 1.8]
    final s = v >= 0 ? 1.0 + v * 0.8 : 1.0 + v * 0.6;
    final t = 128.0 * (1.0 - s);
    return <double>[
      s, 0, 0, 0, t, //
      0, s, 0, 0, t, //
      0, 0, s, 0, t, //
      0, 0, 0, 1, 0, //
    ];
  }

  static List<double> saturationMatrix(double v) {
    // v in [-1, 1] -> sat in [0, 2]
    final s = 1.0 + v;
    final inv = 1.0 - s;
    const rw = 0.2126;
    const gw = 0.7152;
    const bw = 0.0722;
    final r = rw * inv;
    final g = gw * inv;
    final b = bw * inv;
    return <double>[
      r + s, g, b, 0, 0, //
      r, g + s, b, 0, 0, //
      r, g, b + s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }

  static List<double> warmthMatrix(double v) {
    // v in [-1, 1]: positive warms (more red/yellow, less blue), negative cools.
    final rShift = v * 28.0;
    final gShift = v * 6.0;
    final bShift = -v * 28.0;
    return <double>[
      1 + v * 0.08, 0, 0, 0, rShift, //
      0, 1, 0, 0, gShift, //
      0, 0, 1 - v * 0.08, 0, bShift, //
      0, 0, 0, 1, 0, //
    ];
  }

  static List<double> presetMatrix(FilterPreset preset) {
    switch (preset) {
      case FilterPreset.asli:
        return identity();
      case FilterPreset.vivid:
        return multiply(contrastMatrix(0.22), saturationMatrix(0.45));
      case FilterPreset.hangat:
        return multiply(warmthMatrix(0.55), saturationMatrix(0.18));
      case FilterPreset.sejuk:
        return multiply(warmthMatrix(-0.55), contrastMatrix(0.08));
      case FilterPreset.bw:
        return multiply(contrastMatrix(0.20), saturationMatrix(-1.0));
      case FilterPreset.dramatis:
        return multiply(
          brightnessMatrix(-0.10),
          multiply(contrastMatrix(0.52), saturationMatrix(-0.28)),
        );
      case FilterPreset.vintage:
        const sepia = <double>[
          0.393, 0.769, 0.189, 0, 10, //
          0.349, 0.686, 0.168, 0, 6, //
          0.272, 0.534, 0.131, 0, -4, //
          0, 0, 0, 1, 0, //
        ];
        return multiply(contrastMatrix(-0.12), sepia);
      case FilterPreset.sinematik:
        const tealOrange = <double>[
          1.12, 0, 0, 0, 6, //
          0, 1.02, 0.04, 0, 0, //
          -0.06, 0.08, 1.14, 0, 10, //
          0, 0, 0, 1, 0, //
        ];
        return multiply(
          contrastMatrix(0.26),
          multiply(saturationMatrix(0.1), tealOrange),
        );
    }
  }

  /// Composes all adjustment sliders and the selected preset into one 4x5 matrix.
  static List<double> compose({
    double brightness = 0.0,
    double contrast = 0.0,
    double saturation = 0.0,
    double warmth = 0.0,
    double highlights = 0.0,
    double shadows = 0.0,
    FilterPreset preset = FilterPreset.asli,
  }) {
    var m = identity();
    if (preset != FilterPreset.asli) {
      m = multiply(presetMatrix(preset), m);
    }
    // Highlights/shadows approximation via balanced gain + offset curves.
    final effBrightness = (brightness + shadows * 0.35 + highlights * 0.15).clamp(-1.0, 1.0);
    final effContrast = (contrast + highlights * 0.25 - shadows * 0.22).clamp(-1.0, 1.0);

    if (effBrightness.abs() > 0.001) {
      m = multiply(brightnessMatrix(effBrightness), m);
    }
    if (effContrast.abs() > 0.001) {
      m = multiply(contrastMatrix(effContrast), m);
    }
    if (saturation.abs() > 0.001) {
      m = multiply(saturationMatrix(saturation), m);
    }
    if (warmth.abs() > 0.001) {
      m = multiply(warmthMatrix(warmth), m);
    }
    return m;
  }

  /// Inscribed zoom factor so rotating by [degrees] leaves zero black corners.
  /// Must match ImageEditor.java's straightenScale 1:1.
  static double straightenScale(double width, double height, double degrees) {
    final rad = degrees.abs() * math.pi / 180.0;
    final c = math.cos(rad);
    final s = math.sin(rad);
    final w = math.max(1.0, width);
    final h = math.max(1.0, height);
    return math.max((w * c + h * s) / w, (w * s + h * c) / h);
  }
}
