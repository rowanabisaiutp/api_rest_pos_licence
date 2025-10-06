import 'package:flutter/material.dart';
import 'screens/notas_home.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const NotasApp());
}

class NotasApp extends StatelessWidget {
  const NotasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notas Empresariales',
      theme: AppTheme.corporateTheme,
      home: const NotasHomePage(),
    );
  }
}