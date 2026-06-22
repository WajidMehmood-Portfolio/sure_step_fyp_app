import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../helpers/app_theme.dart';
import '../widgets/modern_widgets.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  Future<void> _launchPhone(String phoneNumber) async {
    final url = 'tel:$phoneNumber';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  Future<void> _launchEmail(String email) async {
    final url = 'mailto:$email';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  Future<void> _launchWebsite(String url) async {
    String webUrl = url;
    if (!webUrl.startsWith('http')) {
      webUrl = 'https://$webUrl';
    }
    if (await canLaunchUrl(Uri.parse(webUrl))) {
      await launchUrl(Uri.parse(webUrl));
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
            decoration: BoxDecoration(
              color: AppTheme.primaryTeal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: AppTheme.primaryTeal, size: 20),
          ),
        ),
        title: const Text('ABOUT US'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroSection(),
            const SizedBox(height: 32),
            const SectionHeader(
              title: 'Contact Us',
              subtitle: 'Get in touch with our medical tech team',
            ),
            const SizedBox(height: 16),
            _buildContactGrid(),
            const SizedBox(height: 32),
            _buildAboutCard(),
            const SizedBox(height: 32),
            const SectionHeader(
              title: 'Why Choose Sure Step?',
              subtitle: 'Precision care powered by innovation',
            ),
            const SizedBox(height: 16),
            _buildFeaturesList(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return AnimatedFadeSlideIn(
      child: ModernCard(
        padding: const EdgeInsets.all(32),
        color: AppTheme.surface,
        child: Center(
          child: Column(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.medical_services_outlined, size: 50, color: AppTheme.primaryTeal),
              ),
              const SizedBox(height: 24),
              const Text(
                'Sure Step',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              const Text(
                'Advanced Diabetic Foot Care',
                style: TextStyle(fontSize: 16, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactGrid() {
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 200),
      child: Row(
        children: [
          Expanded(
            child: _ContactCard(
              icon: Icons.phone_outlined,
              label: 'Call',
              value: '+123 456 789',
              color: Colors.green,
              onTap: () => _launchPhone('+123456789'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ContactCard(
              icon: Icons.email_outlined,
              label: 'Email',
              value: 'help@surestep.com',
              color: Colors.blue,
              onTap: () => _launchEmail('help@surestep.com'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ContactCard(
              icon: Icons.language_outlined,
              label: 'Web',
              value: 'surestep.com',
              color: Colors.purple,
              onTap: () => _launchWebsite('surestep.com'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return const AnimatedFadeSlideIn(
      delay: Duration(milliseconds: 300),
      child: ModernCard(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Our Mission',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            SizedBox(height: 12),
            Text(
              'Sure Step is dedicated to revolutionizing diabetic foot care through innovative AI technology. Our mission is to empower individuals to proactively monitor their health and prevent serious complications through early detection and personalized orthopedic care.',
              style: TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesList() {
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 400),
      child: ModernCard(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            _buildFeatureTile(Icons.auto_awesome_outlined, 'AI Diagnostics', 'State-of-the-art ulcer detection algorithms.'),
            _buildFeatureTile(Icons.straighten, 'Precision Sizing', 'Accurate foot measurement via image processing.'),
            _buildFeatureTile(Icons.support_agent_outlined, 'Care Guidance', 'Daily routines and professional support tips.'),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureTile(IconData icon, String title, String desc) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppTheme.primaryTeal.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: AppTheme.primaryTeal, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(desc, style: const TextStyle(fontSize: 12)),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _ContactCard({required this.icon, required this.label, required this.value, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
