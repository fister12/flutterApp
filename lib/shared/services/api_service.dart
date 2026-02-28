import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/constants.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/order_model.dart';
import '../../shared/models/notification_model.dart';
import '../../shared/models/chat_message.dart';
import '../../shared/models/enums.dart';

/// Mock API service that simulates backend calls with local data.
/// Replace this with real Dio/HTTP implementation when backend is ready.
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ============ AUTH ============

  Future<Map<String, dynamic>> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock users
    final mockUsers = _getMockUsers();
    final user = mockUsers.firstWhere(
      (u) => u.email.toLowerCase() == email.toLowerCase(),
      orElse: () => throw Exception('Invalid email or password'),
    );

    final token = 'mock_token_${user.id}_${DateTime.now().millisecondsSinceEpoch}';
    final p = await prefs;
    await p.setString(AppConstants.tokenKey, token);
    await p.setString(AppConstants.userKey, jsonEncode(user.toJson()));

    return {'user': user, 'token': token};
  }

  Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final user = UserModel(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      phone: phone,
      role: role,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final token = 'mock_token_${user.id}';
    final p = await prefs;
    await p.setString(AppConstants.tokenKey, token);
    await p.setString(AppConstants.userKey, jsonEncode(user.toJson()));

    return {'user': user, 'token': token};
  }

  Future<void> logout() async {
    final p = await prefs;
    await p.remove(AppConstants.tokenKey);
    await p.remove(AppConstants.userKey);
  }

  Future<UserModel?> getCurrentUser() async {
    final p = await prefs;
    final userJson = p.getString(AppConstants.userKey);
    if (userJson != null) {
      return UserModel.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    final p = await prefs;
    return p.containsKey(AppConstants.tokenKey);
  }

  Future<bool> isOnboardingComplete() async {
    final p = await prefs;
    return p.getBool(AppConstants.onboardingKey) ?? false;
  }

  Future<void> setOnboardingComplete() async {
    final p = await prefs;
    await p.setBool(AppConstants.onboardingKey, true);
  }

  Future<void> resetPassword(String email) async {
    await Future.delayed(const Duration(milliseconds: 800));
    // Simulate password reset
  }

  // ============ ORDERS ============

  Future<List<OrderModel>> getOrders({
    String? customerId,
    String? manufacturerId,
    OrderStatus? status,
    bool? isDelayed,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    var orders = _getMockOrders();

    if (customerId != null) {
      orders = orders.where((o) => o.customerId == customerId).toList();
    }
    if (manufacturerId != null) {
      orders = orders.where((o) => o.manufacturerId == manufacturerId).toList();
    }
    if (status != null) {
      orders = orders.where((o) => o.status == status).toList();
    }
    if (isDelayed == true) {
      orders = orders.where((o) => o.isDelayed).toList();
    }

    return orders;
  }

  Future<OrderModel> getOrderById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _getMockOrders().firstWhere((o) => o.id == id);
  }

  Future<OrderModel> createOrder({
    required String customerId,
    required String productName,
    required int quantity,
    required String description,
    bool isSample = false,
    String? manufacturerId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    return OrderModel(
      id: 'order_${DateTime.now().millisecondsSinceEpoch}',
      customerId: customerId,
      manufacturerId: manufacturerId ?? 'mfg_1',
      productName: productName,
      quantity: quantity,
      description: description,
      status: OrderStatus.pending,
      currentStage: 0,
      estimatedDelivery: DateTime.now().add(const Duration(days: 14)),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isSampleOrder: isSample,
    );
  }

  Future<OrderModel> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
    int? stage,
    String? notes,
    bool? isDelayed,
    String? delayReason,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final order = _getMockOrders().firstWhere((o) => o.id == orderId);
    return order.copyWith(
      status: status,
      currentStage: stage ?? order.currentStage,
      notes: notes,
      isDelayed: isDelayed ?? order.isDelayed,
      delayReason: delayReason,
      updatedAt: DateTime.now(),
    );
  }

  Future<void> cancelOrder(String orderId) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  // ============ NOTIFICATIONS ============

  Future<List<NotificationModel>> getNotifications() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _getMockNotifications();
  }

  Future<void> markNotificationRead(String notificationId) async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  Future<void> markAllNotificationsRead() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  // ============ CHAT ============

  Future<List<ChatThread>> getChatThreads() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _getMockChatThreads();
  }

  Future<List<ChatMessage>> getChatMessages(String receiverId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _getMockChatMessages();
  }

  Future<ChatMessage> sendMessage({
    required String receiverId,
    required String message,
    String? orderId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'current_user',
      receiverId: receiverId,
      orderId: orderId,
      message: message,
      isMe: true,
      createdAt: DateTime.now(),
    );
  }

  // ============ ADMIN ============

  Future<List<UserModel>> getAllUsers() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _getMockUsers();
  }

  Future<void> toggleUserStatus(String userId, bool isActive) async {
    await Future.delayed(const Duration(milliseconds: 400));
  }

  Future<Map<String, dynamic>> getAnalytics() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return {
      'totalOrders': 156,
      'pendingOrders': 23,
      'completedOrders': 98,
      'delayedOrders': 12,
      'totalCustomers': 45,
      'totalManufacturers': 8,
      'completionRate': 0.87,
      'avgDeliveryDays': 12.5,
      'monthlyOrders': [12, 18, 15, 22, 28, 25, 30, 24, 20, 26, 32, 35],
      'stageDistribution': {
        'Cutting': 15,
        'Closing': 12,
        'Inspection': 8,
        'Dispatch': 5,
      },
    };
  }

  // ============ MOCK DATA ============

  List<UserModel> _getMockUsers() {
    return [
      UserModel(
        id: 'cust_1',
        name: 'John Smith',
        email: 'customer@test.com',
        phone: '+1234567890',
        role: UserRole.customer,
        createdAt: DateTime(2025, 1, 15),
        updatedAt: DateTime(2025, 12, 1),
        isActive: true,
      ),
      UserModel(
        id: 'cust_2',
        name: 'Sarah Johnson',
        email: 'sarah@test.com',
        phone: '+1234567891',
        role: UserRole.customer,
        createdAt: DateTime(2025, 3, 20),
        updatedAt: DateTime(2025, 11, 15),
        isActive: true,
      ),
      UserModel(
        id: 'mfg_1',
        name: 'Premium Textiles',
        email: 'manufacturer@test.com',
        phone: '+1987654321',
        role: UserRole.manufacturer,
        companyName: 'Premium Textiles Ltd.',
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 12, 1),
        isActive: true,
        isVerified: true,
      ),
      UserModel(
        id: 'mfg_2',
        name: 'Quality Fabrics',
        email: 'quality@test.com',
        phone: '+1987654322',
        role: UserRole.manufacturer,
        companyName: 'Quality Fabrics Inc.',
        createdAt: DateTime(2025, 2, 1),
        updatedAt: DateTime(2025, 11, 20),
        isActive: true,
        isVerified: true,
      ),
      UserModel(
        id: 'admin_1',
        name: 'Admin User',
        email: 'admin@test.com',
        phone: '+1555555555',
        role: UserRole.admin,
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 12, 1),
        isActive: true,
      ),
    ];
  }

  List<OrderModel> _getMockOrders() {
    return [
      OrderModel(
        id: 'order_001',
        customerId: 'cust_1',
        customerName: 'John Smith',
        manufacturerId: 'mfg_1',
        manufacturerName: 'Premium Textiles',
        productName: 'Cotton T-Shirts (Round Neck)',
        quantity: 500,
        description: 'White cotton t-shirts, round neck, sizes M-XL',
        status: OrderStatus.closing,
        currentStage: 2,
        estimatedDelivery: DateTime.now().add(const Duration(days: 7)),
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
        isSampleOrder: false,
      ),
      OrderModel(
        id: 'order_002',
        customerId: 'cust_1',
        customerName: 'John Smith',
        manufacturerId: 'mfg_1',
        manufacturerName: 'Premium Textiles',
        productName: 'Polo Shirts',
        quantity: 200,
        description: 'Navy blue polo shirts, embroidered logo, sizes S-XXL',
        status: OrderStatus.cutting,
        currentStage: 1,
        estimatedDelivery: DateTime.now().add(const Duration(days: 14)),
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
        isDelayed: true,
        delayReason: 'Raw material delivery delayed',
      ),
      OrderModel(
        id: 'order_003',
        customerId: 'cust_1',
        customerName: 'John Smith',
        manufacturerId: 'mfg_2',
        manufacturerName: 'Quality Fabrics',
        productName: 'Denim Jeans',
        quantity: 100,
        description: 'Slim fit denim jeans, dark wash',
        status: OrderStatus.delivered,
        currentStage: 4,
        estimatedDelivery: DateTime.now().subtract(const Duration(days: 2)),
        actualDelivery: DateTime.now().subtract(const Duration(days: 1)),
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      OrderModel(
        id: 'order_004',
        customerId: 'cust_2',
        customerName: 'Sarah Johnson',
        manufacturerId: 'mfg_1',
        manufacturerName: 'Premium Textiles',
        productName: 'Summer Dresses',
        quantity: 300,
        description: 'Floral print summer dresses, sizes XS-L',
        status: OrderStatus.inspection,
        currentStage: 3,
        estimatedDelivery: DateTime.now().add(const Duration(days: 3)),
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 4)),
        isSampleOrder: true,
      ),
      OrderModel(
        id: 'order_005',
        customerId: 'cust_2',
        customerName: 'Sarah Johnson',
        manufacturerId: 'mfg_2',
        manufacturerName: 'Quality Fabrics',
        productName: 'Formal Blazers',
        quantity: 50,
        description: 'Black formal blazers, slim fit',
        status: OrderStatus.pending,
        currentStage: 0,
        estimatedDelivery: DateTime.now().add(const Duration(days: 21)),
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
      OrderModel(
        id: 'order_006',
        customerId: 'cust_1',
        customerName: 'John Smith',
        manufacturerId: 'mfg_1',
        manufacturerName: 'Premium Textiles',
        productName: 'Track Pants',
        quantity: 250,
        description: 'Black polyester track pants with side stripes',
        status: OrderStatus.dispatch,
        currentStage: 4,
        estimatedDelivery: DateTime.now().add(const Duration(days: 1)),
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ];
  }

  List<NotificationModel> _getMockNotifications() {
    return [
      NotificationModel(
        id: 'notif_1',
        userId: 'cust_1',
        type: NotificationType.orderUpdate,
        title: 'Order Stage Updated',
        message: 'Your order #001 has moved to Closing stage',
        orderId: 'order_001',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NotificationModel(
        id: 'notif_2',
        userId: 'cust_1',
        type: NotificationType.delay,
        title: 'Order Delayed',
        message: 'Order #002 is delayed: Raw material delivery delayed',
        orderId: 'order_002',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      ),
      NotificationModel(
        id: 'notif_3',
        userId: 'cust_1',
        type: NotificationType.orderUpdate,
        title: 'Order Delivered',
        message: 'Your order #003 has been delivered!',
        orderId: 'order_003',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      NotificationModel(
        id: 'notif_4',
        userId: 'cust_1',
        type: NotificationType.system,
        title: 'Welcome!',
        message: 'Welcome to MFG App. Start by placing your first order.',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      NotificationModel(
        id: 'notif_5',
        userId: 'cust_1',
        type: NotificationType.chat,
        title: 'New Message',
        message: 'You have a new message from Premium Textiles',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ];
  }

  List<ChatThread> _getMockChatThreads() {
    return [
      ChatThread(
        orderId: 'order_001',
        otherUserId: 'mfg_1',
        otherUserName: 'Premium Textiles',
        lastMessage: 'The cutting stage is now complete.',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
        unreadCount: 2,
      ),
      ChatThread(
        orderId: 'order_003',
        otherUserId: 'mfg_2',
        otherUserName: 'Quality Fabrics',
        lastMessage: 'Your order has been dispatched.',
        lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
        unreadCount: 0,
      ),
    ];
  }

  List<ChatMessage> _getMockChatMessages() {
    final now = DateTime.now();
    return [
      ChatMessage(
        id: 'msg_1',
        senderId: 'mfg_1',
        receiverId: 'cust_1',
        orderId: 'order_001',
        message: 'Hello! Your order has been received. We will start cutting soon.',
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
        isMe: false,
      ),
      ChatMessage(
        id: 'msg_2',
        senderId: 'cust_1',
        receiverId: 'mfg_1',
        orderId: 'order_001',
        message: 'Great, thanks! Can you give me an estimated timeline?',
        createdAt: now.subtract(const Duration(days: 2, hours: -1)),
        isRead: true,
        isMe: true,
      ),
      ChatMessage(
        id: 'msg_3',
        senderId: 'mfg_1',
        receiverId: 'cust_1',
        orderId: 'order_001',
        message: 'We estimate about 10-14 days for the full production. Cutting will be done in 3 days.',
        createdAt: now.subtract(const Duration(days: 1, hours: 20)),
        isRead: true,
        isMe: false,
      ),
      ChatMessage(
        id: 'msg_4',
        senderId: 'mfg_1',
        receiverId: 'cust_1',
        orderId: 'order_001',
        message: 'The cutting stage is now complete. Moving to closing stage.',
        createdAt: now.subtract(const Duration(hours: 1)),
        isMe: false,
      ),
    ];
  }
}
