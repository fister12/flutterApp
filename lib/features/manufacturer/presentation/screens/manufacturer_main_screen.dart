import 'package:flutter/material.dart';
import '../../../../config/routes.dart';
import 'manufacturer_dashboard.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import 'manufacturer_profile_screen.dart';

class ManufacturerMainScreen extends StatefulWidget {
  const ManufacturerMainScreen({super.key});

  @override
  State<ManufacturerMainScreen> createState() => _ManufacturerMainScreenState();
}

class _ManufacturerMainScreenState extends State<ManufacturerMainScreen> {
  int _currentIndex = 0;

  final _screens = const [
    ManufacturerDashboard(),
    _IncomingOrdersTab(),
    NotificationsScreen(),
    ManufacturerProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MFG App - Manufacturer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.chatList),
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
            icon: Icon(Icons.inbox_outlined),
            activeIcon: Icon(Icons.inbox),
            label: 'Incoming',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_outlined),
            activeIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business_outlined),
            activeIcon: Icon(Icons.business),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _IncomingOrdersTab extends StatelessWidget {
  const _IncomingOrdersTab();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text(
              'Incoming Orders',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'New order requests will appear here. Check the dashboard for all current orders.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }
}
