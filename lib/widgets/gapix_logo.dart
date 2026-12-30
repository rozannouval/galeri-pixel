import 'package:material_ui/material_ui.dart';

class GapixLogo extends StatelessWidget {
  const GapixLogo({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: const _FoxOutline(),
    child: Image.asset(
      'assets/fox.png',
      width: size,
      height: size,
      excludeFromSemantics: true,
    ),
  );
}

// Normalized outline of the artwork, independent of the launcher tile.
class _FoxOutline extends CustomClipper<Path> {
  const _FoxOutline();
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(23, 91)
      ..quadraticBezierTo(74, 90, 119, 102)
      ..lineTo(146, 134)
      ..lineTo(181, 83)
      ..quadraticBezierTo(220, 65, 277, 51)
      ..quadraticBezierTo(236, 103, 208, 162)
      ..lineTo(230, 153)
      ..lineTo(234, 127)
      ..lineTo(248, 140)
      ..lineTo(260, 117)
      ..lineTo(270, 143)
      ..lineTo(281, 157)
      ..lineTo(301, 166)
      ..lineTo(297, 170)
      ..lineTo(242, 181)
      ..lineTo(202, 220)
      ..lineTo(128, 235)
      ..quadraticBezierTo(115, 249, 86, 250)
      ..quadraticBezierTo(55, 254, 34, 269)
      ..quadraticBezierTo(58, 190, 112, 199)
      ..lineTo(141, 202)
      ..lineTo(152, 177)
      ..lineTo(72, 155)
      ..quadraticBezierTo(50, 114, 23, 91)
      ..close();
    return path.transform(
      Matrix4.diagonal3Values(size.width / 320, size.height / 320, 1).storage,
    );
  }

  @override
  bool shouldReclip(_FoxOutline oldClipper) => false;
}
