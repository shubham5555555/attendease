// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../providers/auth_provider.dart';
// import '../../theme/app_theme.dart';
// import '../../widgets/success_dialog.dart';

// class AdminRegisterScreen extends StatefulWidget {
//   const AdminRegisterScreen({super.key});

//   @override
//   State<AdminRegisterScreen> createState() => _AdminRegisterScreenState();
// }

// class _AdminRegisterScreenState extends State<AdminRegisterScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _companyNameController = TextEditingController();
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _departmentController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _positionController = TextEditingController();
//   final _profileImageUrlController = TextEditingController();
//   bool _isLoading = false;
//   bool _obscurePassword = true;

//   @override
//   void dispose() {
//     _companyNameController.dispose();
//     _nameController.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//     _departmentController.dispose();
//     _phoneController.dispose();
//     _positionController.dispose();
//     _profileImageUrlController.dispose();
//     super.dispose();
//   }

//   Future<void> _handleRegister() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _isLoading = true);

//     final auth = Provider.of<AuthProvider>(context, listen: false);
//     final success = await auth.registerAdmin(
//       companyName: _companyNameController.text.trim(),
//       name: _nameController.text.trim(),
//       email: _emailController.text.trim(),
//       password: _passwordController.text.trim(),
//       department: _departmentController.text.trim().isEmpty 
//           ? null 
//           : _departmentController.text.trim(),
//       phone: _phoneController.text.trim().isEmpty 
//           ? null 
//           : _phoneController.text.trim(),
//       position: _positionController.text.trim().isEmpty 
//           ? null 
//           : _positionController.text.trim(),
//       profileImageUrl: _profileImageUrlController.text.trim().isEmpty 
//           ? null 
//           : _profileImageUrlController.text.trim(),
//     );

//     setState(() => _isLoading = false);

//     if (success && mounted) {
//       // Show success dialog
//       final result = await showDialog<bool>(
//         context: context,
//         barrierDismissible: false,
//         builder: (context) => const SuccessDialog(
//           title: 'Registration Successful!',
//           message: 'Your admin registration is pending approval. You will be notified once approved.',
//           autoCloseDurationSeconds: 3,
//         ),
//       );
//       // Navigate back to login after dialog closes
//       if (mounted && result == true) {
//         Navigator.pop(context);
//       }
//     } else if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(auth.errorMessage.isNotEmpty 
//               ? auth.errorMessage 
//               : 'Failed to register admin'),
//           backgroundColor: AppTheme.accentRed,
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Admin Registration'),
//         backgroundColor: AppTheme.backgroundColor,
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 Text(
//                   'Create Admin Account',
//                   style: Theme.of(context).textTheme.displaySmall,
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 32),

//                 // Company name
//                 _buildTextField(
//                   controller: _companyNameController,
//                   label: 'Company Name',
//                   icon: Icons.business_outlined,
//                 ),
//                 const SizedBox(height: 16),

//                 // Name
//                 _buildTextField(
//                   controller: _nameController,
//                   label: 'Full Name',
//                   icon: Icons.person_outline,
//                 ),
//                 const SizedBox(height: 16),

//                 // Email
//                 _buildTextField(
//                   controller: _emailController,
//                   label: 'Email',
//                   icon: Icons.email_outlined,
//                   keyboardType: TextInputType.emailAddress,
//                 ),
//                 const SizedBox(height: 16),

//                 // Password
//                 TextFormField(
//                   controller: _passwordController,
//                   obscureText: _obscurePassword,
//                   decoration: InputDecoration(
//                     labelText: 'Password',
//                     prefixIcon: const Icon(Icons.lock_outline),
//                     suffixIcon: IconButton(
//                       icon: Icon(
//                         _obscurePassword
//                             ? Icons.visibility_outlined
//                             : Icons.visibility_off_outlined,
//                       ),
//                       onPressed: () {
//                         setState(() => _obscurePassword = !_obscurePassword);
//                       },
//                     ),
//                   ),
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'Please enter a password';
//                     }
//                     if (value.length < 6) {
//                       return 'Password must be at least 6 characters';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 16),

//                 // Department
//                 _buildTextField(
//                   controller: _departmentController,
//                   label: 'Department (Optional)',
//                   icon: Icons.apartment_outlined,
//                   isRequired: false,
//                 ),
//                 const SizedBox(height: 16),

//                 // Phone
//                 _buildTextField(
//                   controller: _phoneController,
//                   label: 'Phone Number (Optional)',
//                   icon: Icons.phone_outlined,
//                   keyboardType: TextInputType.phone,
//                   isRequired: false,
//                 ),
//                 const SizedBox(height: 16),

//                 // Position
//                 _buildTextField(
//                   controller: _positionController,
//                   label: 'Position ',
//                   icon: Icons.badge_outlined,
//                   isRequired: false,
//                 ),
//                 const SizedBox(height: 16),

//                 // Profile Image URL
//                 _buildTextField(
//                   controller: _profileImageUrlController,
//                   label: 'Profile Image URL (Optional)',
//                   icon: Icons.image_outlined,
//                   keyboardType: TextInputType.url,
//                   isRequired: false,
//                 ),
//                 const SizedBox(height: 32),

//                 // Register button
//                 SizedBox(
//                   height: 56,
//                   child: ElevatedButton(
//                     onPressed: _isLoading ? null : _handleRegister,
//                     child: _isLoading
//                         ? const SizedBox(
//                             width: 24,
//                             height: 24,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               valueColor: AlwaysStoppedAnimation<Color>(
//                                 AppTheme.backgroundColor,
//                               ),
//                             ),
//                           )
//                         : const Text('Register Admin'),
//                   ),
//                 ),
//                 const SizedBox(height: 24),

//                 // Back to login
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text(
//                     'Back to Login',
//                     style: TextStyle(color: AppTheme.primaryColor),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     TextInputType keyboardType = TextInputType.text,
//     bool isRequired = true,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardType,
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon),
//       ),
//       validator: (value) {
//         if (isRequired && (value == null || value.isEmpty)) {
//           return 'Please enter $label';
//         }
//         return null;
//       },
//     );
//   }
// }
