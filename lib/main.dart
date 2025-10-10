import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Slow Internet',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(title: 'Slow Internet'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late final InternetConnectionChecker customChecker;

  @override
  void initState() {
    super.initState();
    customChecker = InternetConnectionChecker.createInstance(
      addresses: [
        AddressCheckOption(
          uri: Uri.parse('https://api.coindcx.com'),
          timeout: const Duration(seconds: 1),
        ),
      ],
      slowConnectionConfig: SlowConnectionConfig(
        enableToCheckForSlowConnection: true,
        slowConnectionThreshold: const Duration(seconds: 1),
      ),
    );

    customChecker.onStatusChange.listen((status) {
      if (!mounted) return;
      final label = switch (status) {
        InternetConnectionStatus.slow => 'Your internet is slow',
        InternetConnectionStatus.disconnected => 'You\'re disconnected from the internet',
        _ => null,
      };
      if (label != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              dismissDirection: DismissDirection.none,
              content: Text(label),
              behavior: SnackBarBehavior.fixed,
              duration: const Duration(days: 1),
              // margin: EdgeInsets.only(bottom: 16, left: 16, right: 16),
            ),
          );
      } else {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.business), label: 'Business'),
        ],
      ),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,

        title: Text(widget.title),
      ),
      body: Center(child: FlutterLogo(size: 200)),
    );
  }

  @override
  void dispose() {
    customChecker.dispose();
    super.dispose();
  }
}
