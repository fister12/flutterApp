import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/theme.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/models/enums.dart';
import '../../../customer/presentation/bloc/order_provider.dart';

class AllOrdersScreen extends StatefulWidget {
  const AllOrdersScreen({super.key});

  @override
  State<AllOrdersScreen> createState() => _AllOrdersScreenState();
}

class _AllOrdersScreenState extends State<AllOrdersScreen> {
  OrderStatus? _filter;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<OrderProvider>().loadAllOrders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final filtered = orderProvider.filterOrders(
      status: _filter,
      searchQuery: _searchController.text,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('All Orders')),
      body: Column(
        children: [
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
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip('All', _filter == null, () => setState(() => _filter = null)),
                ...OrderStatus.values.map(
                  (s) => _chip(
                    s.displayName,
                    _filter == s,
                    () => setState(() => _filter = s),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: orderProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const EmptyState(
                        icon: Icons.inbox_outlined,
                        title: 'No orders found',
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
                            subtitle:
                                '${order.customerName} → ${order.manufacturerName}',
                            updatedAt: order.updatedAt,
                            onTap: () {},
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        labelStyle: TextStyle(
          fontSize: 13,
          color: selected ? Colors.white : Colors.grey[700],
        ),
      ),
    );
  }
}
