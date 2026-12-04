import 'package:flutter/material.dart';
import 'package:shop_easy/core/constants/app_colors.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AppColorsScreen(),
    );
  }
}

class AppColorsScreen extends StatelessWidget {
  const AppColorsScreen({super.key});

  Widget _oMau(String tenMau, Color maMasc) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: maMasc,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: maMasc.withValues(alpha: 0.75), width: 1),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          tenMau,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TH 20: Bảng Màu ShopEasy'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _oMau('primary', scheme.primary),
              _oMau('primaryContainer', scheme.primaryContainer),
              _oMau('secondary', scheme.secondary),
              _oMau('success', scheme.tertiary),
              _oMau('error', scheme.error),
              _oMau('background', scheme.surface),
              _oMau('surface', scheme.surfaceContainer),
              _oMau('textPrimary', scheme.onSurface),
              _oMau('textSecondary', scheme.onSurfaceVariant),
              _oMau('divider', scheme.outlineVariant),
            ],
          ),
        ),
      ),
    );
  }
}
