import 'package:flutter/material.dart';
import 'pages/auth_page.dart'; // ✅ <-- use this, not auth_page_wrapper.dart

void main() {
  runApp(const KindleNestApp());
}

class KindleNestApp extends StatelessWidget {
  const KindleNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KindleNest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: AuthPage(), // ✅ no need for onAuthenticated anymore
    );
  }
}
