/// Riverpod 3 retries a failed provider on its own (up to 10 times, with growing pauses). The app
/// shows the error and offers its own "retry" button, so the automatic retry is switched off:
/// the error screen appears at once, as it did on Riverpod 2.
Duration? noProviderRetry(int retryCount, Object error) => null;
