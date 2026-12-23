import 'package:flutter/material.dart';
import 'package:voltaca/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final app = await initializeApp();
  runApp(app);
}
