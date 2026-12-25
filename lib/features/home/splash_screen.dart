import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.next});

  final Widget next;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final VideoPlayerController _controller;
  Timer? _fallbackTimer;
  bool _ready = false;
  bool _failed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _controller = VideoPlayerController.asset(
      'assets/brand/tacia_connect_reveal.mp4',
    );
    _initializeAnimation();
  }

  Future<void> _initializeAnimation() async {
    try {
      await _controller.initialize();
      if (!mounted) return;
      _controller.addListener(_watchPlayback);
      await _controller.setLooping(false);
      await _controller.setVolume(1);
      setState(() => _ready = true);
      await _controller.play();
    } catch (error) {
      debugPrint('TACIA intro animation failed: $error');
      if (!mounted) return;
      setState(() => _failed = true);
      _fallbackTimer = Timer(const Duration(seconds: 3), _continue);
    }
  }

  void _watchPlayback() {
    if (!_controller.value.isInitialized) return;
    if (_controller.value.hasError) {
      debugPrint('TACIA intro playback error: ${_controller.value.errorDescription}');
      _continue();
      return;
    }
    if (_controller.value.isCompleted) _continue();
  }

  void _continue() {
    if (!mounted || _navigated) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => widget.next),
    );
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _controller.removeListener(_watchPlayback);
    _controller.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.expand(
        child: _ready
            ? ClipRect(
                child: SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: _controller.value.size.width,
                      height: _controller.value.size.height,
                      child: VideoPlayer(_controller),
                    ),
                  ),
                ),
              )
            : Center(
                child: _failed
                    ? Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF120D1B),
                          border: Border.all(
                            color: const Color(0xFF7650A8),
                            width: 2,
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/brand/tacia_official_logo.jpg',
                            width: 216,
                            height: 216,
                            fit: BoxFit.contain,
                          ),
                        ),
                      )
                    : const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF8D27FF),
                        ),
                      ),
              ),
      ),
    );
  }
}
