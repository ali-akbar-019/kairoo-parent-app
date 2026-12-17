import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFFFAF9F5),
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFFFAF9F5),
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const KairooApp());
}
