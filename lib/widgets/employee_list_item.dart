import 'package:flutter/material.dart';
import '../models/user.dart';
import '../widgets/employee_detail_dialog.dart';
import '../theme/app_theme.dart';

class EmployeeListItem extends StatelessWidget {
  final User employee;
  final VoidCallback onRefresh;

  const EmployeeListItem({
    super.key,
    required this.employee,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppTheme.primaryColor,
          child: Text(
            employee.name[0].toUpperCase(),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.backgroundColor,
            ),
          ),
        ),
        title: Text(
          employee.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              employee.position ?? 'Employee',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(
                  Icons.business,
                  size: 14,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  employee.department ?? 'N/A',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                      ),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => EmployeeDetailDialog(employee: employee),
          ).then((result) {
            if (result == true) {
              onRefresh();
            }
          });
        },
      ),
    );
  }
}
