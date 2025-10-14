import 'dart:async';

import 'package:example/internet_connectivity_service.dart';
import 'package:flutter/material.dart';

class ConnectivityBannerWrapper extends StatefulWidget {
  final Widget child;
  const ConnectivityBannerWrapper({super.key, required this.child});

  @override
  State<ConnectivityBannerWrapper> createState() => _ConnectivityBannerWrapperState();
}

class _ConnectivityBannerWrapperState extends State<ConnectivityBannerWrapper> {
  var _previousStatus = ConnectivityStatus.online;
  StreamSubscription? _subscription;
  final InternetConnectivityService _service = InternetConnectivityService();

  @override
  void initState() {
    super.initState();
    _service.initialize();
    _subscription = _service.connectivityStream.listen((status) {
      _updateBanner(status);
    });
  }

  void _updateBanner(ConnectivityStatus status) {
    if (status != _previousStatus && mounted) {
      _previousStatus = status;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      if (status != ConnectivityStatus.online) {
        ScaffoldMessenger.of(context).showSnackBar(_buildSnackBar(status));
      }
    }
  }

  SnackBar _buildSnackBar(ConnectivityStatus status) {
    final isOffline = status == ConnectivityStatus.offline;
    return SnackBar(
      content: Text(
        isOffline ? 'No Internet Connection' : 'Slow Internet Connection',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
      ),
      backgroundColor: isOffline ? Colors.red.shade700 : Colors.orange.shade700,
      dismissDirection: DismissDirection.none,
      duration: const Duration(days: 1),
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
