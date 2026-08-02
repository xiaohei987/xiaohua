import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../widgets/gradient_background.dart';

class HistoryReciteHomePage extends StatefulWidget {
  const HistoryReciteHomePage({super.key});
  @override
  State<HistoryReciteHomePage> createState() => _HistoryReciteHomePageState();
}

class _HistoryReciteHomePageState extends State<HistoryReciteHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('历史背诵', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: const GradientBackground(
        child: SafeArea(
          child: Center(
            child: Text('今日任务（建设中）',
                style: TextStyle(color: AppColors.textGrey, fontSize: 15)),
          ),
        ),
      ),
    );
  }
}
