import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/brand_splash.dart';

/// Reads every asset as usual, except the splash animation, which is missing.
class _NoSplashBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    if (key == BrandSplash.asset) {
      return Future.error(FlutterError('Unable to load asset: $key'));
    }
    return rootBundle.load(key);
  }
}

/// An asset bundle whose files never arrive.
class _StuckBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => Completer<ByteData>().future;
}

Widget _host(VoidCallback onFinished, {bool disableAnimations = false}) {
  final splash = Center(child: BrandSplash(onFinished: onFinished));
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(body: splash),
    ),
  );
}

void main() {
  // Every test reads the file anew: a parsed animation stays in this cache.
  setUp(Lottie.cache.clear);

  test('the animation file reads cleanly and lasts 1.05 s', () async {
    final bytes = File(BrandSplash.asset).readAsBytesSync();
    final composition = await LottieComposition.fromBytes(bytes);

    expect(composition.warnings, isEmpty);
    expect(composition.duration, const Duration(milliseconds: 1050));
    expect(composition.bounds.width, 1000);
    expect(composition.bounds.height, 560);
  });

  testWidgets('plays once, then calls onFinished once', (tester) async {
    var finished = 0;
    await tester.runAsync(() async {
      await tester.pumpWidget(_host(() => finished++));
      await AssetLottie(BrandSplash.asset).load();
    });
    await tester.pump();
    expect(finished, 0);

    await tester.pumpAndSettle();
    expect(finished, 1);
  });

  testWidgets('with animations off it ends at once', (tester) async {
    var finished = 0;
    await tester.runAsync(() async {
      await tester.pumpWidget(_host(() => finished++, disableAnimations: true));
      await AssetLottie(BrandSplash.asset).load();
    });
    await tester.pump();

    expect(finished, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a missing file shows the still logo', (tester) async {
    var finished = 0;
    await tester.runAsync(() async {
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _NoSplashBundle(),
          child: _host(() => finished++),
        ),
      );
      // Lets the failed read reach the widget.
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
    expect(finished, 1);
    expect(tester.takeException(), isA<FlutterError>());
  });

  // Keep this test last: Lottie.cache.clear() does not drop a pending read,
  // so this one stays stuck for the rest of the file.
  testWidgets('a file that never arrives does not hold the app', (
    tester,
  ) async {
    var finished = 0;
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _StuckBundle(),
        child: _host(() => finished++),
      ),
    );
    await tester.pump(BrandSplash.stallLimit - const Duration(seconds: 1));
    expect(finished, 0);

    await tester.pump(const Duration(seconds: 1));
    expect(finished, 1);
  });
}
