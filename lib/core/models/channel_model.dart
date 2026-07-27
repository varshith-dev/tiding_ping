enum ChannelType { direct, group, announcement }

class ChatChannel {
  final String id;
  final String name;
  final String description;
  final ChannelType type;
  final List<String> memberIds;
  final List<String> adminIds;
  final String lastMessage;
  final DateTime lastMessageTime;
  final String badgeTag;
  final String colorHex;
  final int unreadCount;

  ChatChannel({
    required this.id,
    required this.name,
    this.description = '',
    this.type = ChannelType.group,
    required this.memberIds,
    List<String>? adminIds,
    this.lastMessage = '',
    DateTime? lastMessageTime,
    this.badgeTag = '[GENERAL]',
    this.colorHex = '#FFE600',
    this.unreadCount = 0,
  })  : adminIds = adminIds ?? memberIds,
        lastMessageTime = lastMessageTime ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.name,
      'memberIds': memberIds,
      'adminIds': adminIds,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime.millisecondsSinceEpoch,
      'badgeTag': badgeTag,
      'colorHex': colorHex,
      'unreadCount': unreadCount,
    };
  }

  factory ChatChannel.fromMap(Map<String, dynamic> map) {
    return ChatChannel(
      id: map['id'] ?? '',
      name: map['name'] ?? 'UNNAMED CHANNEL',
      description: map['description'] ?? '',
      type: ChannelType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ChannelType.group,
      ),
      memberIds: List<String>.from(map['memberIds'] ?? []),
      adminIds: List<String>.from(map['adminIds'] ?? []),
      lastMessage: map['lastMessage'] ?? '',
      lastMessageTime: map['lastMessageTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastMessageTime'])
          : DateTime.now(),
      badgeTag: map['badgeTag'] ?? '[GENERAL]',
      colorHex: map['colorHex'] ?? '#FFE600',
      unreadCount: map['unreadCount'] ?? 0,
    );
  }
}
