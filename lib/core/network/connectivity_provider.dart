import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the phone has a network (Wi-Fi, mobile data, ethernet). `connectivity_plus` says only
/// that a network is *connected*, not that the server answers: a failed request (`noConnection`) is
/// the final word, this is the early hint for the banner and for retrying queued work.
final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  bool online(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
  try {
    yield online(await connectivity.checkConnectivity());
    yield* connectivity.onConnectivityChanged.map(online);
  } on Object {
    // No platform channel (a widget test, an unsupported platform): assume there is a network.
    yield true;
  }
});
