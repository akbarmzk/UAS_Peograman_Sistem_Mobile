import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

/// Tracks network connectivity state reactively across the app.
class ConnectivityService extends GetxService {
  final Connectivity _connectivity = Connectivity();
  final RxBool isOnline = true.obs;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<ConnectivityService> init() async {
    final results = await _connectivity.checkConnectivity();
    isOnline.value = _hasNetwork(results);
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      isOnline.value = _hasNetwork(results);
    });
    return this;
  }

  bool _hasNetwork(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
