import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final bool isAdmin;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: isAdmin ? _buildAdminItems() : _buildEmployeeItems(),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildAdminItems() {
    return [
      _buildNavItem(
        icon: Icons.dashboard_customize_outlined,
        activeIcon: Icons.dashboard_customize,
        label: 'Dashboard',
        index: 0,
      ),
      _buildNavItem(
        icon: Icons.groups_outlined,
        activeIcon: Icons.groups,
        label: 'Employees',
        index: 1,
      ),
      _buildNavItem(
        icon: Icons.task_alt_outlined,
        activeIcon: Icons.task_alt,
        label: 'Requests',
        index: 2,
      ),
      _buildNavItem(
        icon: Icons.assessment_outlined,
        activeIcon: Icons.assessment,
        label: 'Reports',
        index: 3,
      ),
      _buildNavItem(
        icon: Icons.admin_panel_settings_outlined,
        activeIcon: Icons.admin_panel_settings,
        label: 'Settings',
        index: 4,
      ),
    ];
  }

  List<Widget> _buildEmployeeItems() {
    return [
      _buildNavItem(
        icon: Icons.home_work_outlined,
        activeIcon: Icons.home_work,
        label: 'Home',
        index: 0,
      ),
      _buildNavItem(
        icon: Icons.fingerprint_outlined,
        activeIcon: Icons.fingerprint,
        label: 'Attendance',
        index: 1,
      ),
      _buildNavItem(
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month,
        label: 'Leave',
        index: 2,
      ),
      _buildNavItem(
        icon: Icons.fact_check_outlined,
        activeIcon: Icons.fact_check,
        label: 'Requests',
        index: 3,
      ),
      _buildNavItem(
        icon: Icons.account_circle_outlined,
        activeIcon: Icons.account_circle,
        label: 'Profile',
        index: 4,
      ),
    ];
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    final isActive = currentIndex == index;
    
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        borderRadius: BorderRadius.circular(16),
        splashColor: AppTheme.primaryColor.withOpacity(0.1),
        highlightColor: AppTheme.primaryColor.withOpacity(0.05),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.all(8),
                child: Icon(
                  isActive ? activeIcon : icon,
                  color: isActive ? AppTheme.primaryColor : AppTheme.textSecondary,
                  size: isActive ? 28 : 24,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: TextStyle(
                  fontSize: isActive ? 12 : 11,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? AppTheme.primaryColor : AppTheme.textSecondary,
                  letterSpacing: 0.3,
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
