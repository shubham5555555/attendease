import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/employee_list_response.dart';
import '../widgets/employee_detail_dialog.dart';
import '../widgets/api_employee_detail_dialog.dart';
import '../theme/app_theme.dart';

class EmployeeListItem extends StatelessWidget {
  final User? employee;
  final ApiEmployee? apiEmployee;
  final VoidCallback onRefresh;

  const EmployeeListItem({
    super.key,
    this.employee,
    this.apiEmployee,
    required this.onRefresh,
  }) : assert(employee != null || apiEmployee != null, 'Either employee or apiEmployee must be provided');

  String get name => employee?.name ?? apiEmployee!.name;
  String get email => employee?.email ?? apiEmployee!.email;
  String get position => employee?.position ?? apiEmployee!.position;
  String get department => employee?.department ?? apiEmployee!.department;
  String? get profileImageUrl => employee?.profileImageUrl ?? apiEmployee?.profileImageUrl;
  String? get phone => employee?.phone ?? apiEmployee?.phone;
  String? get employeeId => apiEmployee?.employeeId;
  String? get status => apiEmployee?.status;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppTheme.primaryColor,
          child: profileImageUrl != null
              ? ClipOval(
                  child: Image.network(
                    profileImageUrl!,
                    fit: BoxFit.cover,
                    width: 48,
                    height: 48,
                    errorBuilder: (context, error, stackTrace) =>
                        Text(
                          name[0].toUpperCase(),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.backgroundColor,
                          ),
                        ),
                  ),
                )
              : Text(
                  name[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.backgroundColor,
                  ),
                ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (status != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getStatusColor(status!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status!.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            // Text(
            //   position,
            //   style: Theme.of(context).textTheme.bodyMedium,
            // ),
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
                  department,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                      ),
                ),
              ],
            ),
            if (employeeId != null) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    Icons.badge,
                    size: 14,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    employeeId!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                        ),
                  ),
                  if (phone != null) ...[
                    const SizedBox(width: 12),
                    Icon(
                      Icons.phone,
                      size: 14,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      phone!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          if (employee != null) {
            // Show dialog for local database employee
            showDialog(
              context: context,
              builder: (context) => EmployeeDetailDialog(employee: employee!),
            ).then((result) {
              if (result == true) {
                onRefresh();
              }
            });
          } else if (apiEmployee != null) {
            // Show dialog for API employee
            showDialog(
              context: context,
              builder: (context) => ApiEmployeeDetailDialog(
                employeeId: apiEmployee!.id,
                employeeName: apiEmployee!.name,
              ),
            ).then((result) {
              if (result == true) {
                onRefresh();
              }
            });
          }
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.grey;
      case 'suspended':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}
