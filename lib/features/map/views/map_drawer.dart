import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/views/login_screen.dart';

class MapDrawer extends StatelessWidget {
  const MapDrawer({super.key});

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Widget _buildDrawerItem({required IconData icon, required String text, VoidCallback? onTap, Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.textWhite),
      title: Text(text, style: AppTypography.bodyMedium.copyWith(color: color ?? AppColors.textWhite)),
      onTap: onTap ?? () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.deepNavy,
      child: SafeArea(
        child: Column(
          children: [
            // 1. The Header
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.routeAzure,
                    child: const Icon(Icons.person, size: 40, color: AppColors.textWhite),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Driver Name', style: AppTypography.titleMedium.copyWith(color: AppColors.textWhite)),
                        const SizedBox(height: 4),
                        Text('ID: FLEET-1024', style: AppTypography.bodySmall.copyWith(color: AppColors.mutedGray)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: AppColors.mutedGray),
                    onPressed: () {}, // View/Edit Profile placeholder
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.panelNavy),

            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // 2. Core Navigation
                  _buildDrawerItem(icon: Icons.map, text: 'Active Route / Dashboard'),
                  _buildDrawerItem(icon: Icons.history, text: 'Delivery History / Manifest'),
                  _buildDrawerItem(icon: Icons.qr_code_scanner, text: 'Quick Scan'),

                  const Divider(color: AppColors.panelNavy),

                  // 3. Preferences & App Settings
                  _buildDrawerItem(icon: Icons.settings, text: 'App Settings'),
                  _buildDrawerItem(icon: Icons.notifications, text: 'Notifications'),

                  const Divider(color: AppColors.panelNavy),

                  // 4. Support
                  _buildDrawerItem(icon: Icons.headset_mic, text: 'Help & Support'),
                  _buildDrawerItem(icon: Icons.help_outline, text: 'FAQ / Guide'),
                ],
              ),
            ),

            const Divider(color: AppColors.panelNavy),

            // 5. The Footer
            _buildDrawerItem(
              icon: Icons.logout,
              text: 'Logout',
              color: Colors.redAccent,
              onTap: () => _logout(context),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('v1.0.4', style: TextStyle(color: AppColors.mutedGray, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
