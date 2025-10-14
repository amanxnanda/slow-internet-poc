import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

enum ConnectivityStatus { online, slow, offline }

class _CertFreeHttp extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

class InternetConnectivityService {
  final _controller = StreamController<ConnectivityStatus>.broadcast();
  Stream<ConnectivityStatus> get connectivityStream => _controller.stream;

  final Connectivity _connectivity = Connectivity();
  Timer? _timer;

  void initialize() {
    _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _updateConnectionStatus([]));
    _updateConnectionStatus([]);
  }

  Future<void> _updateConnectionStatus(List<ConnectivityResult> result) async {
    if (result.isEmpty) {
      result = await _connectivity.checkConnectivity();
    }

    if (result.contains(ConnectivityResult.none)) {
      _controller.sink.add(ConnectivityStatus.offline);
      return;
    }

    try {
      final stopwatch = Stopwatch()..start();

      final client = _CertFreeHttp().createHttpClient(null);

      final request = await client.getUrl(Uri.parse('https://google.com/generate_204'));
      final response = await request.close().timeout(const Duration(seconds: 5));
      stopwatch.stop();

      if (response.statusCode == 204) {
        if (stopwatch.elapsedMilliseconds > 2000) {
          _controller.sink.add(ConnectivityStatus.slow);
        } else {
          _controller.sink.add(ConnectivityStatus.online);
        }
      } else {
        _controller.sink.add(ConnectivityStatus.offline);
      }
    } on TimeoutException {
      _controller.sink.add(ConnectivityStatus.slow);
    } on SocketException {
      _controller.sink.add(ConnectivityStatus.offline);
    } catch (e) {
      _controller.sink.add(ConnectivityStatus.offline);
    }
  }

  void dispose() {
    _controller.close();
    _timer?.cancel();
  }
}
