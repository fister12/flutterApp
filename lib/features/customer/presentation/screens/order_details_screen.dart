import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/routes.dart';
import '../../../../config/theme.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/models/enums.dart';
import '../bloc/order_provider.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<OrderProvider>().loadOrderDetails(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () {
              final order = context.read<OrderProvider>().selectedOrder;
              if (order != null) {
                Navigator.pushNamed(context, AppRoutes.chat, arguments: {
                  'receiverId': order.manufacturerId ?? '',
                  'receiverName': order.manufacturerName ?? 'Manufacturer',
                  'orderId': order.id,
                });
              }
            },
          ),
        ],
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final order = provider.selectedOrder;
          if (order == null) {
            return const Center(child: Text('Order not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status header
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order #${order.id}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[500],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  order.productName,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            StatusBadge(
                              status: order.status,
                              isDelayed: order.isDelayed,
                            ),
                          ],
                        ),
                        if (order.isDelayed && order.delayReason != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.error.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.warning_amber,
                                    color: AppTheme.error, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Delay: ${order.delayReason}',
                                    style: const TextStyle(
                                      color: AppTheme.error,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Stage Tracker
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Production Progress',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 20),
                        OrderStageTracker(
                          status: order.status,
                          currentStage: order.currentStage,
                          isDelayed: order.isDelayed,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Order Info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Order Information',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _InfoRow('Product', order.productName),
                        _InfoRow('Quantity', '${order.quantity}'),
                        _InfoRow('Description', order.description),
                        _InfoRow('Manufacturer',
                            order.manufacturerName ?? 'Unassigned'),
                        _InfoRow('Type',
                            order.isSampleOrder ? 'Sample' : 'Bulk Order'),
                        _InfoRow(
                            'Placed', AppHelpers.formatDate(order.createdAt)),
                        if (order.estimatedDelivery != null)
                          _InfoRow('Est. Delivery',
                              AppHelpers.formatDate(order.estimatedDelivery!)),
                        if (order.actualDelivery != null)
                          _InfoRow('Delivered',
                              AppHelpers.formatDate(order.actualDelivery!)),
                        if (order.notes != null && order.notes!.isNotEmpty)
                          _InfoRow('Notes', order.notes!),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Actions
                if (order.status == OrderStatus.pending) ...[
                  OutlinedButton.icon(
                    onPressed: () => _showCancelDialog(context),
                    icon: const Icon(Icons.cancel_outlined, color: AppTheme.error),
                    label: const Text(
                      'Cancel Order',
                      style: TextStyle(color: AppTheme.error),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.error),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                if (order.status == OrderStatus.delivered) ...[
                  ElevatedButton.icon(
                    onPressed: () {
                      AppHelpers.showSnackBar(
                          context, 'PDF export coming soon');
                    },
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Download Invoice'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.placeOrder);
                    },
                    icon: const Icon(Icons.replay),
                    label: const Text('Reorder'),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Order'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<OrderProvider>().cancelOrder(widget.orderId);
              Navigator.pop(context);
              AppHelpers.showSnackBar(context, 'Order cancelled');
            },
            child: const Text('Yes, Cancel',
                style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
