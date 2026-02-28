import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/routes.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import 'admin_dashboard.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _currentIndex = 0;

  final _screens = const [
    AdminDashboard(),
    _OrderMonitoringTab(),
    NotificationsScreen(),
    _AdminSettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MFG App - Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people_outline),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.userManagement),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_outlined),
            activeIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class _OrderMonitoringTab extends StatelessWidget {
  const _OrderMonitoringTab();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.monitor, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'Order Monitoring',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Track all ongoing orders across customers and manufacturers.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500]),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.allOrders),
            child: const Text('View All Orders'),
          ),
        ],
      ),
    );
  }
}

class _AdminSettingsTab extends StatelessWidget {
  const _AdminSettingsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SettingItem(
          icon: Icons.people_outline,
          title: 'User Management',
          subtitle: 'Manage customers and manufacturers',
          onTap: () => Navigator.pushNamed(context, AppRoutes.userManagement),
        ),
        _SettingItem(
          icon: Icons.analytics_outlined,
          title: 'Reports & Analytics',
          subtitle: 'View detailed reports',
          onTap: () => Navigator.pushNamed(context, AppRoutes.reports),
        ),
        _SettingItem(
          icon: Icons.notifications_outlined,
          title: 'Notification Settings',
          subtitle: 'Configure system notifications',
          onTap: () {},
        ),
        _SettingItem(
          icon: Icons.security_outlined,
          title: 'Security',
          subtitle: 'API keys, access control',
          onTap: () {},
        ),
        _SettingItem(
          icon: Icons.info_outline,
          title: 'About',
          subtitle: 'App version and info',
          onTap: () {},
        ),
        const SizedBox(height: 16),
        _SettingItem(
          icon: Icons.logout,
          title: 'Sign Out',
          subtitle: '',
          isDestructive: true,
          onTap: () {
            context.read<AuthProvider>().logout();
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.login,
              (route) => false,
            );
          },
        ),
      ],
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const _SettingItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: isDestructive ? Colors.red : null),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isDestructive ? Colors.red : null,
          ),
        ),
        subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
