import 'dart:async';

import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// The Nizom logo of the splash screen: the word "nizom" assembles itself in about a second (the n
/// grows, the graduation cap falls onto it, the other letters rise, the book in the o opens) and
/// stays whole on the last frame (DESIGN.md, "Заставка").
///
/// The animation is [asset], built from `assets/brand/src/nizom-logo.svg` by
/// `tool/build_splash_lottie.py`. [onFinished] is called once: when the animation has played, at
/// once when animations are turned off in the system, when the file cannot be read, and at the
/// latest after [stallLimit], so the start-up never stalls on the splash.
class BrandSplash extends StatefulWidget {
  const BrandSplash({super.key, required this.onFinished, this.semanticLabel});

  static const String asset = 'assets/brand/splash.json';

  /// Width of the word: the same as the logo on the login screen.
  static const double logoWidth = 220;

  /// The animation is 1000 by 560 units with the word 872 units wide in the middle; the rest is
  /// room for the falling cap and the rising letters.
  static const double width = logoWidth * 1000 / 872;
  static const double height = width * 560 / 1000;

  /// A safety net: even if the file neither loads nor fails, the splash lets the app go on.
  static const Duration stallLimit = Duration(seconds: 4); // design-ok: timer

  final VoidCallback onFinished;

  /// What a screen reader says for the logo.
  final String? semanticLabel;

  @override
  State<BrandSplash> createState() => _BrandSplashState();
}

class _BrandSplashState extends State<BrandSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Timer _stall;
  late bool _reduced;
  var _finished = false;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addStatusListener(_onStatus);
    _stall = Timer(BrandSplash.stallLimit, _finish);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.reduced(context);
  }

  @override
  void dispose() {
    _stall.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _finish();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _stall.cancel();
    widget.onFinished();
  }

  /// Plays the loaded animation once; with animations off, jumps to the last frame and finishes
  /// right away instead of waiting for [stallLimit].
  void _play(LottieComposition composition) {
    if (_reduced) {
      _controller.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _finish();
      });
      return;
    }
    _controller.duration = composition.duration;
    _controller.forward();
  }

  /// The still logo when the animation cannot be read: the error is reported and start-up goes on.
  Widget _fallback(BuildContext context, Object error, StackTrace? stack) {
    if (!_failed) {
      _failed = true;
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'brand splash',
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _finish();
      });
    }
    return Image.asset(
      'assets/brand/nizom_logo.png',
      width: BrandSplash.logoWidth,
      excludeFromSemantics: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      image: true,
      child: ExcludeSemantics(
        child: SizedBox(
          width: BrandSplash.width,
          height: BrandSplash.height,
          child: Lottie.asset(
            BrandSplash.asset,
            controller: _controller,
            frameRate: FrameRate.max,
            onLoaded: _play,
            errorBuilder: _fallback,
          ),
        ),
      ),
    );
  }
}
