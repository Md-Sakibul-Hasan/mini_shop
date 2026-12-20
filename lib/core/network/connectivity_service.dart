import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class ConnectivityService extends GetxService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  final RxBool isConnected = true.obs;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<void> init() async {
    final platformAvailable = await refresh();
    if (!platformAvailable || isClosed) return;

    try {
      _subscription = _connectivity.onConnectivityChanged.listen(
        _updateStatus,
        onError: (_) {},
      );
    } catch (_) {
      // API request outcomes still drive the offline UI if the plugin fails.
    }
  }

  Future<bool> refresh() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _updateStatus(results);
      return true;
    } catch (_) {
      // Keep the last known status if the platform channel is unavailable.
      return false;
    }
  }

  void _updateStatus(List<ConnectivityResult> results) {
    if (isClosed) return;

    final connected = results.isNotEmpty &&
        results.any((result) => result != ConnectivityResult.none);
    isConnected.value = connected;
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
