import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/server.dart';
import 'state/connection_controller.dart';
import 'theme/app_theme.dart';
import 'ui/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const BlookStyleApp());
}

class BlookStyleApp extends StatefulWidget {
  const BlookStyleApp({super.key});

  @override
  State<BlookStyleApp> createState() => _BlookStyleAppState();
}

class _BlookStyleAppState extends State<BlookStyleApp> {
  late final ConnectionController _controller = ConnectionController(
    recent: kDemoRecent,
    whitelist: kDemoWhitelist,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildBlookTheme(),
      home: HomeScreen(controller: _controller),
    );
  }
}
