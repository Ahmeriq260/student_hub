import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

/// A single line in the live password requirements checklist.
class PasswordRuleRow extends StatelessWidget {
  final String label;
  final bool satisfied;

  const PasswordRuleRow({
    super.key,
    required this.label,
    required this.satisfied,
  });

  @override
  Widget build(BuildContext context) {
    final color = satisfied ? AppTheme.neonGreen : AppTheme.textMuted;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: satisfied
                  ? AppTheme.neonGreen.withOpacity(0.18)
                  : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: satisfied ? AppTheme.neonGreen : AppTheme.textMuted,
                width: 1.4,
              ),
              boxShadow: satisfied
                  ? AppTheme.glow(AppTheme.neonGreen, intensity: 0.35)
                  : null,
            ),
            child: satisfied
                ? const Icon(Icons.check,
                    size: 12, color: AppTheme.neonGreen)
                : null,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: color,
              fontWeight: satisfied ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
