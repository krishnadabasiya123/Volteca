import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:voltaca/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final app = await initializeApp();
  runApp(DevicePreview(enabled: false, builder: (context) => app));
}
