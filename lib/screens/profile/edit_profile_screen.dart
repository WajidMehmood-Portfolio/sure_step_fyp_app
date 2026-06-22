import 'package:flutter/material.dart';
import '../../widgets/custom_text_field.dart';
import '../../helpers/app_theme.dart';
import '../../widgets/modern_widgets.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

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
            decoration: BoxDecoration(
              color: AppTheme.primaryTeal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: AppTheme.primaryTeal, size: 20),
          ),
        ),
        title: const Text('EDIT PROFILE'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildAvatarSection(),
            const SizedBox(height: 32),
            _buildFormSection(context),
            const SizedBox(height: 40),
            GradientButton(
              text: 'Save Changes',
              onPressed: () {
                // Logic remains same (none in original)
              },
              icon: Icons.check_circle_outline,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    return AnimatedFadeSlideIn(
      child: Center(
        child: Stack(
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.primaryTeal, width: 2),
                color: AppTheme.primaryTeal.withValues(alpha: 0.05),
              ),
              child: const Icon(Icons.person_outline, size: 60, color: AppTheme.primaryTeal),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppTheme.primaryTeal,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSection(BuildContext context) {
    return const AnimatedFadeSlideIn(
      delay: Duration(milliseconds: 200),
      child: ModernCard(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Personal Information',
              subtitle: 'Keep your contact details up to date',
            ),
            SizedBox(height: 24),
            CustomTextField(
              label: 'First Name',
              initialValue: 'Malik',
              prefixIcon: Icon(Icons.person_outline, size: 20, color: AppTheme.primaryTeal),
            ),
            SizedBox(height: 20),
            CustomTextField(
              label: 'Last Name',
              initialValue: 'Wajid',
              prefixIcon: Icon(Icons.person_outline, size: 20, color: AppTheme.primaryTeal),
            ),
            SizedBox(height: 20),
            CustomTextField(
              label: 'Email Address',
              initialValue: 'wajid123@gmail.com',
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icon(Icons.email_outlined, size: 20, color: AppTheme.primaryTeal),
            ),
          ],
        ),
      ),
    );
  }
}
