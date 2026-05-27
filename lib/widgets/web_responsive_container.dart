import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Centers content in a max-width phone-sized column — works on both web and mobile.
class ResponsiveShell extends StatelessWidget {
  final Widget child;
  const ResponsiveShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Container(
          color: AppColors.bg,
          child: child,
        ),
      ),
    );
  }
}
