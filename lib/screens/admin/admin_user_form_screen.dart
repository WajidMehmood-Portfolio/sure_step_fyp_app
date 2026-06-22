import 'package:flutter/material.dart';
import 'package:sure_step/services/admin_service.dart';
import '../../helpers/app_theme.dart';
import '../../widgets/modern_widgets.dart';
import '../../widgets/custom_text_field.dart';

class AdminUserFormScreen extends StatefulWidget {
  final dynamic user;
  const AdminUserFormScreen({super.key, this.user});

  @override
  State<AdminUserFormScreen> createState() => _AdminUserFormScreenState();
}

class _AdminUserFormScreenState extends State<AdminUserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final AdminService _adminService = AdminService();
  bool _isLoading = false;

  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  late TextEditingController _usernameController;
  late TextEditingController _ageController;
  late TextEditingController _weightController;
  late TextEditingController _footSizeController;
  late TextEditingController _purposeController;

  bool get isEditing => widget.user != null;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.user?['first_name'] ?? '');
    _lastNameController = TextEditingController(text: widget.user?['last_name'] ?? '');
    _emailController = TextEditingController(text: widget.user?['email'] ?? '');
    _usernameController = TextEditingController(text: widget.user?['username'] ?? '');
    _ageController = TextEditingController(text: widget.user?['age']?.toString() ?? '');
    _weightController = TextEditingController(text: widget.user?['weight']?.toString() ?? '');
    _footSizeController = TextEditingController(text: widget.user?['foot_size']?.toString() ?? '');
    _purposeController = TextEditingController(text: widget.user?['purpose'] ?? '');
  }

  Future<void> _saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userData = {
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'email': _emailController.text.trim(),
      'username': _usernameController.text.trim(),
      'password_hash': 'default123',
      if (_ageController.text.isNotEmpty) 'age': int.tryParse(_ageController.text),
      if (_weightController.text.isNotEmpty) 'weight': double.tryParse(_weightController.text),
      if (_footSizeController.text.isNotEmpty) 'foot_size': double.tryParse(_footSizeController.text),
      if (_purposeController.text.isNotEmpty) 'purpose': _purposeController.text.trim(),
    };

    Map<String, dynamic> result;
    if (isEditing) {
      result = await _adminService.updateUser(widget.user['id'], userData);
    } else {
      result = await _adminService.createUser(userData);
    }

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Saved successfully'),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['error'] ?? 'Failed to save'),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppTheme.primaryTeal.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.arrow_back_rounded, color: AppTheme.primaryTeal, size: 20),
          ),
        ),
        title: Text(isEditing ? 'EDIT USER' : 'ADD USER'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                AnimatedFadeSlideIn(
                  child: ModernCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(title: 'Basic Information', subtitle: 'Primary identity details'),
                        const SizedBox(height: 24),
                        CustomTextField(
                          label: 'First Name',
                          controller: _firstNameController,
                          prefixIcon: const Icon(Icons.person_outline, size: 20, color: AppTheme.primaryTeal),
                          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Last Name',
                          controller: _lastNameController,
                          prefixIcon: const Icon(Icons.person_outline, size: 20, color: AppTheme.primaryTeal),
                          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Email Address',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: const Icon(Icons.email_outlined, size: 20, color: AppTheme.primaryTeal),
                          validator: (v) => (v == null || !v.contains('@')) ? 'Invalid email' : null,
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Username',
                          controller: _usernameController,
                          prefixIcon: const Icon(Icons.alternate_email, size: 20, color: AppTheme.primaryTeal),
                          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AnimatedFadeSlideIn(
                  delay: const Duration(milliseconds: 200),
                  child: ModernCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(title: 'Physical Profile', subtitle: 'Used for medical calculations'),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Age',
                                controller: _ageController,
                                keyboardType: TextInputType.number,
                                prefixIcon: const Icon(Icons.calendar_today_outlined, size: 20, color: AppTheme.primaryTeal),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: CustomTextField(
                                label: 'Weight (kg)',
                                controller: _weightController,
                                keyboardType: TextInputType.number,
                                prefixIcon: const Icon(Icons.monitor_weight_outlined, size: 20, color: AppTheme.primaryTeal),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Foot Size (cm)',
                          controller: _footSizeController,
                          keyboardType: TextInputType.number,
                          prefixIcon: const Icon(Icons.straighten, size: 20, color: AppTheme.primaryTeal),
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Purpose/Activity',
                          controller: _purposeController,
                          prefixIcon: const Icon(Icons.run_circle_outlined, size: 20, color: AppTheme.primaryTeal),
                          hintText: 'e.g. Walking, Running',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                GradientButton(
                  text: isEditing ? 'Update User' : 'Create User Account',
                  onPressed: _isLoading ? null : _saveUser,
                  isLoading: _isLoading,
                  icon: isEditing ? Icons.check_circle_outline : Icons.add_circle_outline,
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _footSizeController.dispose();
    _purposeController.dispose();
    super.dispose();
  }
}
