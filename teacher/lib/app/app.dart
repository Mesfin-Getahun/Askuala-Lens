import 'package:flutter/material.dart';

import '../features/navigation/presentation/main_shell.dart';
import 'theme/app_theme.dart';

class AskulaApp extends StatelessWidget {
  const AskulaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Askula Teacher',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const MainShell(),
    );
  }
}
