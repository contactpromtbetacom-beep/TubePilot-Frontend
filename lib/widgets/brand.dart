import 'package:material_ui/material_ui.dart';

/// TubePilot mascot logo and two-tone wordmark.
class BrandLogo extends StatelessWidget {
  final double size;
  const BrandLogo({super.key, required this.size});
  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/mascot.png', width: size, height: size, filterQuality: FilterQuality.medium);
}

class BrandName extends StatelessWidget {
  final double size;
  const BrandName({super.key, required this.size});
  @override
  Widget build(BuildContext context) => Text.rich(
        const TextSpan(children: [
          TextSpan(text: 'Tube', style: TextStyle(color: Color(0xFFF4F5FA))),
          TextSpan(text: 'Pilot', style: TextStyle(color: Color(0xFF7EA6FF))),
        ]),
        style: TextStyle(fontSize: size, fontWeight: FontWeight.w800),
      );
}
