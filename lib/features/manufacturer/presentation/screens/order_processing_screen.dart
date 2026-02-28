import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/theme.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/models/enums.dart';
import '../../../customer/presentation/bloc/order_provider.dart';

class OrderProcessingScreen extends StatefulWidget {
  final String orderId;

  const OrderProcessingScreen({super.key, required this.orderId});

  @override
  State<OrderProcessingScreen> createState() => _OrderProcessingScreenState();
}

class _OrderProcessingScreenState extends State<OrderProcessingScreen> {
  final _notesController = TextEditingController();
  final _delayReasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<OrderProvider>().loadOrderDetails(widget.orderId);
  }

  @override
  void dispose() {
    _notesController.dispose();
    _delayReasonController.dispose();
    super.dispose();
  }

  Future<void> _advanceStage() async {
    final provider = context.read<OrderProvider>();
    final order = provider.selectedOrder;
    if (order == null) return;

    OrderStatus nextStatus;
    int nextStage;

    switch (order.status) {
      case OrderStatus.pending:
        nextStatus = OrderStatus.cutting;
        nextStage = 1;
        break;
      case OrderStatus.cutting:
        nextStatus = OrderStatus.closing;
        nextStage = 2;
        break;
      case OrderStatus.closing:
        nextStatus = OrderStatus.inspection;
        nextStage = 3;
        break;
      case OrderStatus.inspection:
        nextStatus = OrderStatus.dispatch;
        nextStage = 4;
        break;
      case OrderStatus.dispatch:
        nextStatus = OrderStatus.delivered;
        nextStage = 4;
        break;
      default:
        return;
    }

    final success = await provider.updateOrderStatus(
      orderId: order.id,
      status: nextStatus,
      stage: nextStage,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (mounted && success) {
      AppHelpers.showSnackBar(context, 'Stage updated to ${nextStatus.displayName}');
      _notesController.clear();
    }
  }

  void _showDelayDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Delay'),
        content: TextField(
          controller: _delayReasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter reason for delay...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _reportDelay();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Report Delay'),
          ),
        ],
      ),
    );
  }

  Future<void> _reportDelay() async {
    final provider = context.read<OrderProvider>();
    final order = provider.selectedOrder;
    if (order == null) return;

    final success = await provider.updateOrderStatus(
      orderId: order.id,
      status: order.status,
      isDelayed: true,
      delayReason: _delayReasonController.text,
    );

    if (mounted && success) {
      AppHelpers.showSnackBar(context, 'Delay reported', isError: true);
      _delayReasonController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Process Order')),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.selectedOrder == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final order = provider.selectedOrder;
          if (order == null) {
            return const Center(child: Text('Order not found'));
          }

          final canAdvance = order.status != OrderStatus.delivered &&
              order.status != OrderStatus.cancelled;

          return LoadingOverlay(
            isLoading: provider.isLoading,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Info Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.productName,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Order #${order.id}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(
                                status: order.status,
                                isDelayed: order.isDelayed,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _DetailRow(Icons.person_outline,
                              'Customer: ${order.customerName ?? 'Unknown'}'),
                          _DetailRow(Icons.inventory_2_outlined,
                              'Quantity: ${order.quantity}'),
                          _DetailRow(Icons.description_outlined,
                              order.description),
                          if (order.estimatedDelivery != null)
                            _DetailRow(Icons.calendar_today_outlined,
                                'Est. Delivery: ${AppHelpers.formatDate(order.estimatedDelivery!)}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stage tracker card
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

                  // Delay warning
                  if (order.isDelayed && order.delayReason != null)
                    Card(
                      color: AppTheme.error.withOpacity(0.05),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber,
                                color: AppTheme.error),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Delay Reported',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.error,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    order.delayReason!,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Notes
                  if (canAdvance) ...[
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Add Notes (optional)',
                        hintText: 'Enter any notes about this stage...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Action buttons
                    if (order.status == OrderStatus.pending) ...[
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _advanceStage,
                              icon: const Icon(Icons.check),
                              label: const Text('Accept Order'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.success,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                context
                                    .read<OrderProvider>()
                                    .cancelOrder(order.id);
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.close,
                                  color: AppTheme.error),
                              label: const Text('Reject',
                                  style: TextStyle(color: AppTheme.error)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppTheme.error),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      ElevatedButton.icon(
                        onPressed: _advanceStage,
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(order.status == OrderStatus.dispatch
                            ? 'Mark as Delivered'
                            : 'Advance to Next Stage'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _showDelayDialog,
                        icon: const Icon(Icons.warning_amber,
                            color: AppTheme.error),
                        label: const Text('Report Delay',
                            style: TextStyle(color: AppTheme.error)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.error),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _DetailRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[500]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
