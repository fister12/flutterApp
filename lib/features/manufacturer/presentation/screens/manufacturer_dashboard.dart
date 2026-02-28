import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/routes.dart';
import '../../../../config/theme.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/models/enums.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../../../customer/presentation/bloc/order_provider.dart';

class ManufacturerDashboard extends StatefulWidget {
  const ManufacturerDashboard({super.key});

  @override
  State<ManufacturerDashboard> createState() => _ManufacturerDashboardState();
}

class _ManufacturerDashboardState extends State<ManufacturerDashboard> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      context.read<OrderProvider>().loadOrders(manufacturerId: user.id);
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
              user?.companyName ?? user?.name ?? 'Manufacturer',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Production Overview',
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
                  title: 'Pending',
                  value: '${orderProvider.pendingOrders.length}',
                  icon: Icons.hourglass_empty,
                  color: AppTheme.info,
                ),
                StatCard(
                  title: 'In Progress',
                  value: '${orderProvider.activeOrderCount - orderProvider.pendingOrders.length}',
                  icon: Icons.settings,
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

            // Pending orders requiring action
            const Text(
              'Needs Attention',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            if (orderProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (orderProvider.pendingOrders.isEmpty &&
                orderProvider.delayedOrders.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('All caught up! No pending actions.'),
                  ),
                ),
              )
            else ...[
              // Delayed orders first
              ...orderProvider.delayedOrders.map(
                (order) => OrderCard(
                  orderId: order.id,
                  productName: order.productName,
                  quantity: order.quantity,
                  status: order.status,
                  isDelayed: true,
                  subtitle: order.customerName,
                  updatedAt: order.updatedAt,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.orderProcessing,
                    arguments: order.id,
                  ),
                ),
              ),
              // Then pending
              ...orderProvider.pendingOrders.map(
                (order) => OrderCard(
                  orderId: order.id,
                  productName: order.productName,
                  quantity: order.quantity,
                  status: order.status,
                  subtitle: order.customerName,
                  updatedAt: order.updatedAt,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.orderProcessing,
                    arguments: order.id,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Active orders
            const Text(
              'In Production',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            ...orderProvider.activeOrders
                .where((o) =>
                    o.status != OrderStatus.pending && !o.isDelayed)
                .map(
                  (order) => OrderCard(
                    orderId: order.id,
                    productName: order.productName,
                    quantity: order.quantity,
                    status: order.status,
                    subtitle: order.customerName,
                    updatedAt: order.updatedAt,
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.orderProcessing,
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
