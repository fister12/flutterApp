import 'enums.dart';

class OrderModel {
  final String id;
  final String customerId;
  final String? customerName;
  final String? manufacturerId;
  final String? manufacturerName;
  final String productName;
  final int quantity;
  final String description;
  final OrderStatus status;
  final int currentStage;
  final DateTime? estimatedDelivery;
  final DateTime? actualDelivery;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDelayed;
  final String? delayReason;
  final List<String> attachments;
  final String? notes;
  final bool isSampleOrder;
  final double? totalAmount;

  const OrderModel({
    required this.id,
    required this.customerId,
    this.customerName,
    this.manufacturerId,
    this.manufacturerName,
    required this.productName,
    required this.quantity,
    required this.description,
    required this.status,
    this.currentStage = 0,
    this.estimatedDelivery,
    this.actualDelivery,
    required this.createdAt,
    required this.updatedAt,
    this.isDelayed = false,
    this.delayReason,
    this.attachments = const [],
    this.notes,
    this.isSampleOrder = false,
    this.totalAmount,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String?,
      manufacturerId: json['manufacturerId'] as String?,
      manufacturerName: json['manufacturerName'] as String?,
      productName: json['productName'] as String,
      quantity: json['quantity'] as int,
      description: json['description'] as String? ?? '',
      status: OrderStatusExtension.fromString(json['status'] as String),
      currentStage: json['currentStage'] as int? ?? 0,
      estimatedDelivery: json['estimatedDelivery'] != null
          ? DateTime.parse(json['estimatedDelivery'] as String)
          : null,
      actualDelivery: json['actualDelivery'] != null
          ? DateTime.parse(json['actualDelivery'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isDelayed: json['isDelayed'] as bool? ?? false,
      delayReason: json['delayReason'] as String?,
      attachments: (json['attachments'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      notes: json['notes'] as String?,
      isSampleOrder: json['isSampleOrder'] as bool? ?? false,
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'manufacturerId': manufacturerId,
      'manufacturerName': manufacturerName,
      'productName': productName,
      'quantity': quantity,
      'description': description,
      'status': status.name.toUpperCase(),
      'currentStage': currentStage,
      'estimatedDelivery': estimatedDelivery?.toIso8601String(),
      'actualDelivery': actualDelivery?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isDelayed': isDelayed,
      'delayReason': delayReason,
      'attachments': attachments,
      'notes': notes,
      'isSampleOrder': isSampleOrder,
      'totalAmount': totalAmount,
    };
  }

  OrderModel copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? manufacturerId,
    String? manufacturerName,
    String? productName,
    int? quantity,
    String? description,
    OrderStatus? status,
    int? currentStage,
    DateTime? estimatedDelivery,
    DateTime? actualDelivery,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDelayed,
    String? delayReason,
    List<String>? attachments,
    String? notes,
    bool? isSampleOrder,
    double? totalAmount,
  }) {
    return OrderModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      manufacturerId: manufacturerId ?? this.manufacturerId,
      manufacturerName: manufacturerName ?? this.manufacturerName,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      description: description ?? this.description,
      status: status ?? this.status,
      currentStage: currentStage ?? this.currentStage,
      estimatedDelivery: estimatedDelivery ?? this.estimatedDelivery,
      actualDelivery: actualDelivery ?? this.actualDelivery,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDelayed: isDelayed ?? this.isDelayed,
      delayReason: delayReason ?? this.delayReason,
      attachments: attachments ?? this.attachments,
      notes: notes ?? this.notes,
      isSampleOrder: isSampleOrder ?? this.isSampleOrder,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }
}
