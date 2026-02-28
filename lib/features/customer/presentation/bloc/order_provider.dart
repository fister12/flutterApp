import 'package:flutter/foundation.dart';
import '../../../../shared/models/order_model.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/services/api_service.dart';

class OrderProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<OrderModel> _orders = [];
  OrderModel? _selectedOrder;
  bool _isLoading = false;
  String? _error;

  List<OrderModel> get orders => _orders;
  OrderModel? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<OrderModel> get activeOrders =>
      _orders.where((o) => o.status != OrderStatus.delivered && o.status != OrderStatus.cancelled).toList();

  List<OrderModel> get completedOrders =>
      _orders.where((o) => o.status == OrderStatus.delivered).toList();

  List<OrderModel> get delayedOrders =>
      _orders.where((o) => o.isDelayed).toList();

  List<OrderModel> get pendingOrders =>
      _orders.where((o) => o.status == OrderStatus.pending).toList();

  int get totalOrders => _orders.length;
  int get activeOrderCount => activeOrders.length;
  int get completedOrderCount => completedOrders.length;
  int get delayedOrderCount => delayedOrders.length;

  Future<void> loadOrders({String? customerId, String? manufacturerId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _apiService.getOrders(
        customerId: customerId,
        manufacturerId: manufacturerId,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAllOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _apiService.getOrders();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOrderDetails(String orderId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _selectedOrder = await _apiService.getOrderById(orderId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createOrder({
    required String customerId,
    required String productName,
    required int quantity,
    required String description,
    bool isSample = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final order = await _apiService.createOrder(
        customerId: customerId,
        productName: productName,
        quantity: quantity,
        description: description,
        isSample: isSample,
      );
      _orders.insert(0, order);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
    int? stage,
    String? notes,
    bool? isDelayed,
    String? delayReason,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updated = await _apiService.updateOrderStatus(
        orderId: orderId,
        status: status,
        stage: stage,
        notes: notes,
        isDelayed: isDelayed,
        delayReason: delayReason,
      );

      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = updated;
      }
      _selectedOrder = updated;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> cancelOrder(String orderId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.cancelOrder(orderId);
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(
          status: OrderStatus.cancelled,
          updatedAt: DateTime.now(),
        );
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<OrderModel> filterOrders({
    OrderStatus? status,
    bool? isDelayed,
    String? searchQuery,
  }) {
    var filtered = _orders.toList();

    if (status != null) {
      filtered = filtered.where((o) => o.status == status).toList();
    }
    if (isDelayed == true) {
      filtered = filtered.where((o) => o.isDelayed).toList();
    }
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered.where((o) {
        return o.productName.toLowerCase().contains(query) ||
            o.id.toLowerCase().contains(query) ||
            o.description.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }
}
