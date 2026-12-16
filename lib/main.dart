import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFFF7F8F5),
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFFF7F8F5),
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const KairooApp());
}
