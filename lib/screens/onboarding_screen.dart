import '../widgets/app_decor.dart';
import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../widgets/brand.dart';
import 'login_screen.dart';

/// First launch: ONE simple Welcome screen (light page with the play-icon pattern, plum wave at the
/// bottom, "Welcome / Your YouTube Growth Partner", round arrow button). The arrow opens the
/// Sign Up page directly.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _in;
  bool _going = false;

  @override
  void initState() {
    super.initState();
    _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_going) return;
    _going = true;
    await StorageService.setOnboarded();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen())); // Sign Up shows first
  }

  Widget _orbit(double dx, double dy, IconData icon, Color color) => Align(
        alignment: Alignment(dx, dy),
        child: CircleAvatar(radius: 22, backgroundColor: color, child: Icon(icon, color: Colors.white, size: 24)),
      );

  Widget _ring(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF2B3247))),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D16),
      body: SafeArea(
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _in, curve: Curves.easeOut),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) => Stack(
                      alignment: Alignment.center,
                      children: [
                        for (final s in const [190.0, 300.0, 410.0])
                          OverflowBox(maxWidth: s, maxHeight: s, child: _ring(s)),
                        const BrandLogo(size: 118),
                        _orbit(-0.7, -0.75, Icons.face_rounded, const Color(0xFFE9914D)),
                        _orbit(-0.45, -0.5, Icons.location_on_rounded, const Color(0xFF4B7BF0)),
                        _orbit(0.75, -0.45, Icons.face_rounded, const Color(0xFFC9A227)),
                        _orbit(-0.85, 0.15, Icons.play_arrow_rounded, const Color(0xFFFF3B47)),
                        _orbit(-0.45, 0.35, Icons.trending_up_rounded, const Color(0xFF16A34A)),
                        _orbit(0.7, 0.5, Icons.rocket_launch_rounded, const Color(0xFF2563EB)),
                        _orbit(-0.3, 0.75, Icons.face_rounded, const Color(0xFFD9649B)),
                      ],
                    ),
                  ),
                ),
                const BrandName(size: 26),
                const SizedBox(height: 8),
                const Text('Welcome to Tube Pilot',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFF4F5FA), fontSize: 29, fontWeight: FontWeight.w800)),
                const Text('Start Here',
                    style: TextStyle(color: Color(0xFF7EA6FF), fontSize: 29, fontWeight: FontWeight.w800)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _finish,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1D4ED8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    child: const Text('Get Started', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
