enum MessageType { text, image, system }

class ChatMessage {
  final String id;
  final String channelId;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final List<String> readBy;
  final Map<String, String> reactions; // emoji -> userNames/userIds

  ChatMessage({
    required this.id,
    required this.channelId,
    required this.senderId,
    required this.senderName,
    this.senderAvatar = '',
    required this.content,
    this.type = MessageType.text,
    DateTime? timestamp,
    List<String>? readBy,
    Map<String, String>? reactions,
  })  : timestamp = timestamp ?? DateTime.now(),
        readBy = readBy ?? [],
        reactions = reactions ?? {};

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'channelId': channelId,
      'senderId': senderId,
      'senderName': senderName,
      'senderAvatar': senderAvatar,
      'content': content,
      'type': type.name,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'readBy': readBy,
      'reactions': reactions,
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] ?? '',
      channelId: map['channelId'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? 'UNKNOWN',
      senderAvatar: map['senderAvatar'] ?? '',
      content: map['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => MessageType.text,
      ),
      timestamp: map['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['timestamp'])
          : DateTime.now(),
      readBy: List<String>.from(map['readBy'] ?? []),
      reactions: Map<String, String>.from(map['reactions'] ?? {}),
    );
  }
}
