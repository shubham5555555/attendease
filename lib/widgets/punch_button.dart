import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PunchButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool isEnabled;
  final bool isPrimary;
  final VoidCallback onTap;

  const PunchButton({
    super.key,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isEnabled,
    this.isPrimary = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: Card(
        color: isPrimary ? AppTheme.cardColor : AppTheme.surfaceColor,
        child: InkWell(
          onTap: isEnabled ? onTap : null,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: 32,
                  color: isPrimary ? AppTheme.primaryColor : AppTheme.textPrimary,
                ),
                const SizedBox(height: 16),
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: isPrimary ? AppTheme.primaryColor : AppTheme.textPrimary,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
