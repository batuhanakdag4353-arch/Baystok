import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'pages/login_page.dart';

class BayStokApp extends StatelessWidget {
  const BayStokApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BayStok',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: AppColors.headerBlue,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      home: const LoginPage(),
    );
  }
}
