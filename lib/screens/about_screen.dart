import 'package:flutter/material.dart';

import '../data/shop_info.dart';
import '../services/launcher_service.dart';
import '../theme/app_theme.dart';
import '../utils/ui_helpers.dart';
import '../widgets/instagram_icon.dart';
import 'admin_screen.dart';

/// Boutique information with shortcuts to Instagram, WhatsApp, phone and maps.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launch(
    BuildContext context,
    Future<bool> Function() action,
  ) async {
    final opened = await action();
    if (!context.mounted) return;
    if (!opened) {
      showMessage(context, 'Could not open this link on your device.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('THE BOUTIQUE')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Center(
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo.png',
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                semanticLabel: 'Orelle Bijoux logo',
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.diamond_outlined,
                  size: 64,
                  color: AppColors.gold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            ShopInfo.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 26,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            ShopInfo.tagline,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: 20),
          // Boutique story card.
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.blush,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Orelle Bijoux creates fine gold jewelry: rings, bracelets, '
              'necklaces and earrings designed to be worn every day and '
              'kept for a lifetime. Choose your piece in the app and send '
              'your order in one tap.',
              style: TextStyle(height: 1.5),
            ),
          ),
          const SizedBox(height: 22),
          // External social, messaging, phone, and map shortcuts.
          const Text(
            'Find us',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _ContactTile(
            leading: const InstagramBadge(size: 44),
            title: 'Instagram',
            subtitle: '@${ShopInfo.instagramHandle}',
            onTap: () => _launch(context, LauncherService.openInstagram),
          ),
          const SizedBox(height: 10),
          _ContactTile(
            icon: Icons.chat_outlined,
            title: 'WhatsApp',
            subtitle: 'Ask a question or order',
            onTap: () => _launch(
              context,
              () => LauncherService.openWhatsApp('Hello Orelle Bijoux!'),
            ),
          ),
          const SizedBox(height: 10),
          _ContactTile(
            icon: Icons.phone_outlined,
            title: 'Call',
            subtitle: ShopInfo.phone,
            onTap: () => _launch(context, LauncherService.callShop),
          ),
          const SizedBox(height: 10),
          _ContactTile(
            icon: Icons.location_on_outlined,
            title: 'Visit the boutique',
            subtitle: ShopInfo.city,
            onTap: () => _launch(context, LauncherService.openMap),
          ),
          const SizedBox(height: 22),
          const Text(
            'Management',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _ContactTile(
            icon: Icons.admin_panel_settings_outlined,
            title: 'Boutique Admin',
            subtitle: 'Add products with camera or gallery photos',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdminScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    this.icon,
    this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  }) : assert(icon != null || leading != null);

  final IconData? icon;
  final Widget? leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.beige),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              leading ??
                  // Boutique story card.
          Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.babyPink,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: AppColors.goldDark),
                  ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.mutedBrown),
            ],
          ),
        ),
      ),
    );
  }
}
