enum UserRole { customer, manufacturer, admin }

enum OrderStatus {
  pending,
  cutting,
  closing,
  inspection,
  dispatch,
  delivered,
  cancelled,
}

enum NotificationType { orderUpdate, delay, chat, system }

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.customer:
        return 'Customer';
      case UserRole.manufacturer:
        return 'Manufacturer';
      case UserRole.admin:
        return 'Admin';
    }
  }

  static UserRole fromString(String value) {
    switch (value.toUpperCase()) {
      case 'CUSTOMER':
        return UserRole.customer;
      case 'MANUFACTURER':
        return UserRole.manufacturer;
      case 'ADMIN':
        return UserRole.admin;
      default:
        return UserRole.customer;
    }
  }
}

extension OrderStatusExtension on OrderStatus {
  String get displayName {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.cutting:
        return 'Cutting';
      case OrderStatus.closing:
        return 'Closing';
      case OrderStatus.inspection:
        return 'Final Inspection';
      case OrderStatus.dispatch:
        return 'Dispatch';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  int get stageNumber {
    switch (this) {
      case OrderStatus.pending:
        return 0;
      case OrderStatus.cutting:
        return 1;
      case OrderStatus.closing:
        return 2;
      case OrderStatus.inspection:
        return 3;
      case OrderStatus.dispatch:
        return 4;
      case OrderStatus.delivered:
        return 5;
      case OrderStatus.cancelled:
        return -1;
    }
  }

  static OrderStatus fromString(String value) {
    switch (value.toUpperCase()) {
      case 'PENDING':
        return OrderStatus.pending;
      case 'CUTTING':
        return OrderStatus.cutting;
      case 'CLOSING':
        return OrderStatus.closing;
      case 'INSPECTION':
        return OrderStatus.inspection;
      case 'DISPATCH':
        return OrderStatus.dispatch;
      case 'DELIVERED':
        return OrderStatus.delivered;
      case 'CANCELLED':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }
}
