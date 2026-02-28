class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String? orderId;
  final String message;
  final List<String> attachments;
  final bool isRead;
  final bool isMe;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    this.orderId,
    required this.message,
    this.attachments = const [],
    this.isRead = false,
    this.isMe = false,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      senderId: json['senderId'] as String,
      receiverId: json['receiverId'] as String,
      orderId: json['orderId'] as String?,
      message: json['message'] as String,
      attachments: (json['attachments'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      isRead: json['isRead'] as bool? ?? false,
      isMe: json['isMe'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'orderId': orderId,
      'message': message,
      'attachments': attachments,
      'isRead': isRead,
      'isMe': isMe,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class ChatThread {
  final String orderId;
  final String otherUserId;
  final String otherUserName;
  final String? otherUserImage;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  const ChatThread({
    required this.orderId,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserImage,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });

  factory ChatThread.fromJson(Map<String, dynamic> json) {
    return ChatThread(
      orderId: json['orderId'] as String? ?? '',
      otherUserId: json['participantId'] as String,
      otherUserName: json['participantName'] as String,
      otherUserImage: json['participantImage'] as String?,
      lastMessage: json['lastMessage'] as String,
      lastMessageTime: DateTime.parse(json['lastMessageTime'] as String),
      unreadCount: json['unreadCount'] as int? ?? 0,
    );
  }
}
