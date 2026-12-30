import 'package:material_ui/material_ui.dart';

class GapixLogo extends StatelessWidget {
  const GapixLogo({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * .26),
    child: Image.asset(
      'assets/fox.png',
      width: size,
      height: size,
      excludeFromSemantics: true,
    ),
  );
}
