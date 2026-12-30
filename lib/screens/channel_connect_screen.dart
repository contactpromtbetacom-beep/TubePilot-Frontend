import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_provider.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import '../widgets/referral_dialog.dart';
import 'chat_screen.dart';

class ChannelConnectScreen extends StatefulWidget {
  final bool isFirstTime;
  const ChannelConnectScreen({super.key, required this.isFirstTime});

  @override
  State<ChannelConnectScreen> createState() => _ChannelConnectScreenState();
}

class _ChannelConnectScreenState extends State<ChannelConnectScreen> {
  bool _busy = false;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkExistingChannel());
  }

  Future<void> _checkExistingChannel() async {
    try {
      final result = await ApiService.instance.getYoutubeChannel();
      final channel = result['channel'];
      if (result['success'] == true && channel is Map && mounted) {
        await _complete(channel);
        return;
      }
    } catch (_) {}
    if (mounted) setState(() => _checking = false);
  }

  Future<void> _connect() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final accessToken = await context.read<AuthProvider>().authorizeYoutubeChannel();
      await ApiService.instance.connectYoutube(accessToken);
      final result = await ApiService.instance.getYoutubeChannel();
      final channel = result['channel'];
      if (result['success'] != true || channel is! Map) {
        throw Exception('YouTube connection could not be verified. Please try again.');
      }
      if (mounted) await _complete(channel);
    } catch (error) {
      if (mounted) showApiError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _complete(Map channel) async => _leave();

  /// First time: referral popup, then straight to chat. Otherwise go back where we came from.
  Future<void> _leave() async {
    if (!mounted) return;
    if (!widget.isFirstTime) {
      Navigator.of(context).pop();
      return;
    }
    await showReferralDialog(context);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ChatScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final waiting = _busy || _checking;
    return PopScope(
      canPop: !widget.isFirstTime,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0A0D16), Color(0xFF2563EB), Color(0xFFC3CFE6)],
              stops: [0, 0.68, 1],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                children: [
                  const Text('Made for YouTube creators', style: TextStyle(color: Color(0xFF9AA3BA))),
                  const Spacer(flex: 2),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.smart_display_rounded, color: Color(0xFFFF0000), size: 46),
                      ),
                      BrandLogo(size: 80),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text('Insights and strategy tailored to you.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, height: 1.2)),
                  const SizedBox(height: 16),
                  const Text('Growth opportunities powered by real data.',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text('TubePilot requests permission to see your channel and upload videos only when you approve.',
                      textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFD5D9E6), fontSize: 12)),
                  const Spacer(flex: 3),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: waiting ? null : _connect,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0A0D16),
                        disabledBackgroundColor: Colors.white70,
                      ),
                      icon: waiting
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.smart_display_rounded, color: Color(0xFFFF0000)),
                      label: Text(_checking ? 'Checking channel...' : 'Connect YouTube',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: waiting ? null : _leave,
                    child: const Text('Skip for now',
                        style: TextStyle(color: Color(0xFF0A0D16), fontWeight: FontWeight.w800, decoration: TextDecoration.underline)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
