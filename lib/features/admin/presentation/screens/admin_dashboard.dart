import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/routes.dart';
import '../../../../config/theme.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../../../customer/presentation/bloc/order_provider.dart';
import '../bloc/admin_provider.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<OrderProvider>().loadAllOrders();
    context.read<AdminProvider>().loadUsers();
    context.read<AdminProvider>().loadAnalytics();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final adminProvider = context.watch<AdminProvider>();
    final analytics = adminProvider.analytics;

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Admin Dashboard',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'System Overview',
              style: TextStyle(fontSize: 15, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),

            // Stats
            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                StatCard(
                  title: 'Total Orders',
                  value: '${analytics['totalOrders'] ?? orderProvider.totalOrders}',
                  icon: Icons.shopping_bag,
                  color: AppTheme.primaryColor,
                ),
                StatCard(
                  title: 'Active Orders',
                  value: '${orderProvider.activeOrderCount}',
                  icon: Icons.pending_actions,
                  color: AppTheme.warning,
                ),
                StatCard(
                  title: 'Customers',
                  value: '${analytics['totalCustomers'] ?? adminProvider.customers.length}',
                  icon: Icons.people,
                  color: AppTheme.info,
                ),
                StatCard(
                  title: 'Manufacturers',
                  value: '${analytics['totalManufacturers'] ?? adminProvider.manufacturers.length}',
                  icon: Icons.factory,
                  color: AppTheme.secondaryColor,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Performance
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Performance',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _PerformanceRow(
                      label: 'Completion Rate',
                      value: '${((analytics['completionRate'] as double? ?? 0) * 100).toStringAsFixed(0)}%',
                      progress: analytics['completionRate'] as double? ?? 0,
                      color: AppTheme.success,
                    ),
                    const SizedBox(height: 12),
                    _PerformanceRow(
                      label: 'Delayed Orders',
                      value: '${analytics['delayedOrders'] ?? orderProvider.delayedOrderCount}',
                      progress: orderProvider.totalOrders > 0
                          ? orderProvider.delayedOrderCount / orderProvider.totalOrders
                          : 0,
                      color: AppTheme.error,
                    ),
                    const SizedBox(height: 12),
                    _PerformanceRow(
                      label: 'Avg. Delivery',
                      value: '${(analytics['avgDeliveryDays'] as double? ?? 0).toStringAsFixed(1)} days',
                      progress: 0.7,
                      color: AppTheme.info,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Quick Actions
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ActionCard(
                    icon: Icons.people_outline,
                    label: 'Manage Users',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.userManagement),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.list_alt,
                    label: 'All Orders',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.allOrders),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.analytics_outlined,
                    label: 'Reports',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.reports),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent delayed orders
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Delayed Orders',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.allOrders),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (orderProvider.delayedOrders.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: AppTheme.success),
                      const SizedBox(width: 12),
                      Text(
                        'No delayed orders!',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...orderProvider.delayedOrders.take(3).map(
                    (order) => OrderCard(
                      orderId: order.id,
                      productName: order.productName,
                      quantity: order.quantity,
                      status: order.status,
                      isDelayed: true,
                      subtitle: '${order.customerName} → ${order.manufacturerName}',
                      updatedAt: order.updatedAt,
                      onTap: () {},
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _PerformanceRow extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color color;

  const _PerformanceRow({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: progress.clamp(0, 1),
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(color),
          borderRadius: BorderRadius.circular(4),
          minHeight: 6,
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Icon(icon, color: AppTheme.primaryColor, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
