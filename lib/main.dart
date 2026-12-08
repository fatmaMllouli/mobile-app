import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/shop_state.dart';
import 'theme/app_theme.dart';

/// Application entry point.
/// Ensures Flutter bindings are ready and loads any admin-added products
/// from local storage before rendering the home screen.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ShopState.instance.loadCustomProducts();
  runApp(const OrelleApp());
}

/// Root widget configuring the boutique title, theme, and initial route.
class OrelleApp extends StatelessWidget {
  const OrelleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Orelle Bijoux',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}
