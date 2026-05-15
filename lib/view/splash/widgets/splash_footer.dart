import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:flutter/material.dart';

class SplashFooter extends StatelessWidget {
  const SplashFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 60,
      left: 0,
      right: 0,
      child: Center(
        child: Text(
          'POWERED BY GEMINI',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}
