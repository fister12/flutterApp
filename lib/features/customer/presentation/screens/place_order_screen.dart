import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/utils/helpers.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../bloc/order_provider.dart';

class PlaceOrderScreen extends StatefulWidget {
  const PlaceOrderScreen({super.key});

  @override
  State<PlaceOrderScreen> createState() => _PlaceOrderScreenState();
}

class _PlaceOrderScreenState extends State<PlaceOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isSampleOrder = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is bool && args) {
      _isSampleOrder = true;
    }
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final orderProvider = context.read<OrderProvider>();
    final success = await orderProvider.createOrder(
      customerId: user.id,
      productName: _productNameController.text.trim(),
      quantity: int.parse(_quantityController.text.trim()),
      description: _descriptionController.text.trim(),
      isSample: _isSampleOrder,
    );

    if (!mounted) return;

    if (success) {
      AppHelpers.showSnackBar(context, 'Order placed successfully!');
      Navigator.pop(context);
    } else {
      AppHelpers.showSnackBar(
        context,
        orderProvider.error ?? 'Failed to place order',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isSampleOrder ? 'New Sample Order' : 'Place Order'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order type toggle
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sample Order',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Request a sample before bulk ordering',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: _isSampleOrder,
                        onChanged: (v) => setState(() => _isSampleOrder = v),
                        activeColor: AppTheme.primaryColor,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Product name
              TextFormField(
                controller: _productNameController,
                textInputAction: TextInputAction.next,
                validator: (v) => Validators.required(v, 'Product name'),
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  hintText: 'e.g., Cotton T-Shirts',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
              ),
              const SizedBox(height: 16),

              // Quantity
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: Validators.quantity,
                decoration: InputDecoration(
                  labelText: _isSampleOrder ? 'Sample Quantity' : 'Quantity',
                  hintText: _isSampleOrder ? 'e.g., 10' : 'e.g., 500',
                  prefixIcon: const Icon(Icons.production_quantity_limits),
                ),
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                validator: (v) => Validators.required(v, 'Description'),
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText:
                      'Specify colors, sizes, materials, and any special requirements...',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 60),
                    child: Icon(Icons.description_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Attachments placeholder
              OutlinedButton.icon(
                onPressed: () {
                  AppHelpers.showSnackBar(
                      context, 'File attachment coming soon');
                },
                icon: const Icon(Icons.attach_file),
                label: const Text('Add Attachments'),
              ),
              const SizedBox(height: 32),

              // Submit
              Consumer<OrderProvider>(
                builder: (context, provider, _) {
                  return ElevatedButton(
                    onPressed: provider.isLoading ? null : _placeOrder,
                    child: provider.isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(_isSampleOrder
                            ? 'Request Sample'
                            : 'Place Order'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
