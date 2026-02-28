import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/routes.dart';
import '../../../../config/theme.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/models/enums.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../bloc/order_provider.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      context.read<OrderProvider>().loadOrders(customerId: user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final orderProvider = context.watch<OrderProvider>();

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            Text(
              'Hello, ${user?.name.split(' ').first ?? 'there'}!',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Here\'s your order overview',
              style: TextStyle(fontSize: 15, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),

            // Quick Stats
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
                  value: '${orderProvider.totalOrders}',
                  icon: Icons.shopping_bag_outlined,
                  color: AppTheme.primaryColor,
                ),
                StatCard(
                  title: 'Active',
                  value: '${orderProvider.activeOrderCount}',
                  icon: Icons.pending_actions,
                  color: AppTheme.warning,
                ),
                StatCard(
                  title: 'Completed',
                  value: '${orderProvider.completedOrderCount}',
                  icon: Icons.check_circle_outline,
                  color: AppTheme.success,
                ),
                StatCard(
                  title: 'Delayed',
                  value: '${orderProvider.delayedOrderCount}',
                  icon: Icons.warning_amber,
                  color: AppTheme.error,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Actions
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.add_shopping_cart,
                    label: 'New Order',
                    color: AppTheme.primaryColor,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.placeOrder),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.science_outlined,
                    label: 'Sample Order',
                    color: AppTheme.secondaryColor,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.placeOrder,
                        arguments: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.support_agent,
                    label: 'Support',
                    color: AppTheme.warning,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.chatList),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Active Orders
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Active Orders',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.orderHistory),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (orderProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (orderProvider.activeOrders.isEmpty)
              const EmptyState(
                icon: Icons.inbox_outlined,
                title: 'No active orders',
                subtitle: 'Place a new order to get started',
              )
            else
              ...orderProvider.activeOrders.take(5).map(
                    (order) => OrderCard(
                      orderId: order.id,
                      productName: order.productName,
                      quantity: order.quantity,
                      status: order.status,
                      isDelayed: order.isDelayed,
                      subtitle: order.manufacturerName,
                      updatedAt: order.updatedAt,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.orderDetails,
                        arguments: order.id,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
