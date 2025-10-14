import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Interval to recheck the internet connection
const _checkInterval = Duration(seconds: 5);

/// Duration to wait for a response before considering the request failed
const _idleTimeout = Duration(seconds: 1);

/// Duration after which the connection is considered slow
const _timeoutDuration = Duration(seconds: 1);

enum ConnectivityStatus { online, slow, offline }

class InternetConnectivityService {
  InternetConnectivityService({HttpClient? httpClient, Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity(),
      _httpClient = httpClient ?? (HttpClient()..badCertificateCallback = (_, __, ___) => true);

  final HttpClient _httpClient;
  final Connectivity _connectivity;

  final _controller = StreamController<ConnectivityStatus>.broadcast();
  Stream<ConnectivityStatus> get connectivityStream => _controller.stream;

  Timer? _timer;

  void initialize() {
    _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    _timer = Timer.periodic(_checkInterval, (_) => _updateConnectionStatus([]));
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

      final request = await _httpClient.getUrl(Uri.parse('https://google.com/generate_204'));
      final response = await request.close().timeout(_idleTimeout);
      stopwatch.stop();

      if (response.statusCode == 204) {
        if (stopwatch.elapsedMilliseconds > _timeoutDuration.inMilliseconds) {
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
