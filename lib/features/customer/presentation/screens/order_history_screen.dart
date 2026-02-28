import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/routes.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/models/enums.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../bloc/order_provider.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  OrderStatus? _filterStatus;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final filtered = orderProvider.filterOrders(
      status: _filterStatus,
      searchQuery: _searchController.text,
    );

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search orders...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
        ),

        // Filter chips
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _FilterChip(
                label: 'All',
                isSelected: _filterStatus == null,
                onTap: () => setState(() => _filterStatus = null),
              ),
              ...OrderStatus.values.map(
                (status) => _FilterChip(
                  label: status.displayName,
                  isSelected: _filterStatus == status,
                  onTap: () => setState(() => _filterStatus = status),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Order list
        Expanded(
          child: filtered.isEmpty
              ? const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders found',
                  subtitle: 'Try adjusting your search or filters',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final order = filtered[index];
                    return OrderCard(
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
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        labelStyle: TextStyle(
          fontSize: 13,
          color: isSelected ? Colors.white : Colors.grey[700],
        ),
      ),
    );
  }
}
