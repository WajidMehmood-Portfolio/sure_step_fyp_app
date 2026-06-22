import 'package:flutter/material.dart';
import 'package:sure_step/services/admin_service.dart';
import '../../helpers/app_theme.dart';
import '../../widgets/modern_widgets.dart';
import '../../widgets/custom_text_field.dart';

class AdminShoeFormScreen extends StatefulWidget {
  final dynamic shoe;
  const AdminShoeFormScreen({super.key, this.shoe});

  @override
  State<AdminShoeFormScreen> createState() => _AdminShoeFormScreenState();
}

class _AdminShoeFormScreenState extends State<AdminShoeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final AdminService _adminService = AdminService();
  bool _isLoading = false;

  late TextEditingController _nameController;
  late TextEditingController _sizeRangeController;
  late TextEditingController _detailsController;
  late TextEditingController _ulcerBuyUrlController;
  late TextEditingController _ulcerImageUrlController;
  late TextEditingController _nonulcerBuyUrlController;
  late TextEditingController _nonulcerImageUrlController;

  bool get isEditing => widget.shoe != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.shoe?['shoe_name'] ?? '');
    _sizeRangeController = TextEditingController(text: widget.shoe?['size_range'] ?? '');
    _detailsController = TextEditingController(text: widget.shoe?['shoe_details'] ?? '');
    _ulcerBuyUrlController = TextEditingController(text: widget.shoe?['ulcer_buy_url'] ?? '');
    _ulcerImageUrlController = TextEditingController(text: widget.shoe?['ulcer_image_url'] ?? '');
    _nonulcerBuyUrlController = TextEditingController(text: widget.shoe?['nonulcer_buy_url'] ?? '');
    _nonulcerImageUrlController = TextEditingController(text: widget.shoe?['nonulcer_image_url'] ?? '');
  }

  Future<void> _saveShoe() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final shoeData = {
      'shoe_name': _nameController.text.trim(),
      'size_range': _sizeRangeController.text.trim(),
      'shoe_details': _detailsController.text.trim(),
      'ulcer_buy_url': _ulcerBuyUrlController.text.trim(),
      'ulcer_image_url': _ulcerImageUrlController.text.trim(),
      'nonulcer_buy_url': _nonulcerBuyUrlController.text.trim(),
      'nonulcer_image_url': _nonulcerImageUrlController.text.trim(),
    };

    Map<String, dynamic> result;
    if (isEditing) {
      result = await _adminService.updateShoe(widget.shoe['id'], shoeData);
    } else {
      result = await _adminService.createShoe(shoeData);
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
        title: Text(isEditing ? 'EDIT SHOE' : 'ADD NEW SHOE'),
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
                        const SectionHeader(title: 'Basic Info', subtitle: 'Public product identity'),
                        const SizedBox(height: 24),
                        CustomTextField(
                          label: 'Shoe Name',
                          controller: _nameController,
                          prefixIcon: const Icon(Icons.shopping_bag_outlined, color: AppTheme.primaryTeal),
                          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Size Range',
                          controller: _sizeRangeController,
                          prefixIcon: const Icon(Icons.straighten, color: AppTheme.primaryTeal),
                          hintText: 'e.g. 24.5 - 29.6 cm',
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Detailed Description',
                          controller: _detailsController,
                          maxLines: 4,
                          prefixIcon: const Icon(Icons.description_outlined, color: AppTheme.primaryTeal),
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
                        const SectionHeader(title: 'Ulcer-Friendly Data', subtitle: 'Shown to patients with ulcers'),
                        const SizedBox(height: 24),
                        CustomTextField(
                          label: 'Purchase URL (Ulcer)',
                          controller: _ulcerBuyUrlController,
                          prefixIcon: const Icon(Icons.link, color: AppTheme.warning),
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Image URL (Ulcer)',
                          controller: _ulcerImageUrlController,
                          prefixIcon: const Icon(Icons.image_outlined, color: AppTheme.warning),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AnimatedFadeSlideIn(
                  delay: const Duration(milliseconds: 400),
                  child: ModernCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(title: 'Regular Data', subtitle: 'Shown to regular health profiles'),
                        const SizedBox(height: 24),
                        CustomTextField(
                          label: 'Purchase URL (Regular)',
                          controller: _nonulcerBuyUrlController,
                          prefixIcon: const Icon(Icons.link, color: AppTheme.primaryTeal),
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Image URL (Regular)',
                          controller: _nonulcerImageUrlController,
                          prefixIcon: const Icon(Icons.image_outlined, color: AppTheme.primaryTeal),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                GradientButton(
                  text: isEditing ? 'Update Shoe Entry' : 'Add to Catalog',
                  onPressed: _isLoading ? null : _saveShoe,
                  isLoading: _isLoading,
                  icon: isEditing ? Icons.check_circle_outline : Icons.add_business_outlined,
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
    _nameController.dispose();
    _sizeRangeController.dispose();
    _detailsController.dispose();
    _ulcerBuyUrlController.dispose();
    _ulcerImageUrlController.dispose();
    _nonulcerBuyUrlController.dispose();
    _nonulcerImageUrlController.dispose();
    super.dispose();
  }
}
