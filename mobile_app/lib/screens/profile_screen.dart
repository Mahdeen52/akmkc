import 'package:flutter/material.dart';
import '../theme_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
        automaticallyImplyLeading: true,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          // Profile Header
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1A2980), const Color(0xFF26D0CE)]
                    : [Colors.deepPurple, Colors.deepPurple.shade300],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, size: 36, color: Colors.white),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YouNeed User',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '+880 1XXXXXXXXX',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section: Services
          _buildSectionHeader(context, 'Services'),
          _buildTile(
            context,
            icon: Icons.volunteer_activism,
            color: Colors.teal,
            title: 'Community Help',
            subtitle: 'View & create donation requests',
            onTap: () => Navigator.pushNamed(context, '/donation'),
          ),
          _buildTile(
            context,
            icon: Icons.credit_score,
            color: Colors.blueAccent,
            title: 'Credit Status',
            subtitle: 'Check your credit score & history',
            onTap: () => Navigator.pushNamed(context, '/credit'),
          ),
          _buildTile(
            context,
            icon: Icons.account_balance_wallet_outlined,
            color: Colors.green,
            title: 'Due Payments',
            subtitle: 'View pending installments',
            onTap: () => Navigator.pushNamed(context, '/due-payment'),
          ),
          _buildTile(
            context,
            icon: Icons.receipt_long,
            color: Colors.orange,
            title: 'Transactions',
            subtitle: 'View all your transactions',
            onTap: () => Navigator.pushNamed(context, '/'),
          ),

          const Divider(height: 32, indent: 16, endIndent: 16),

          // Section: Account
          _buildSectionHeader(context, 'Account'),
          _buildTile(
            context,
            icon: Icons.verified_user_outlined,
            color: Colors.purple,
            title: 'KYC Verification',
            subtitle: 'Verify your identity',
            onTap: () => Navigator.pushNamed(context, '/kyc'),
          ),
          _buildTile(
            context,
            icon: Icons.notifications_outlined,
            color: Colors.amber.shade700,
            title: 'Notifications',
            subtitle: 'View all notifications',
            onTap: () => Navigator.pushNamed(context, '/notifications'),
          ),

          const Divider(height: 32, indent: 16, endIndent: 16),

          // Section: Preferences
          _buildSectionHeader(context, 'Preferences'),
          _buildTile(
            context,
            icon: isDark ? Icons.light_mode : Icons.dark_mode,
            color: isDark ? Colors.amber : Colors.indigo,
            title: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            subtitle: 'Change app appearance',
            onTap: () {
              themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),

          const Divider(height: 32, indent: 16, endIndent: 16),

          // Logout
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Logout', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
