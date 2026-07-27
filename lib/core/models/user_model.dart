class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String avatarUrl;
  final String statusMessage;
  final bool isOnline;
  final DateTime lastSeen;
  final String accentColorHex;

  AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.avatarUrl = '',
    this.statusMessage = 'READY TO CHAT // NEO BRUTALIST',
    this.isOnline = true,
    DateTime? lastSeen,
    this.accentColorHex = '#FFE600',
  }) : lastSeen = lastSeen ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'statusMessage': statusMessage,
      'isOnline': isOnline,
      'lastSeen': lastSeen.millisecondsSinceEpoch,
      'accentColorHex': accentColorHex,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? 'ANONYMOUS',
      avatarUrl: map['avatarUrl'] ?? '',
      statusMessage: map['statusMessage'] ?? 'READY TO CHAT // NEO BRUTALIST',
      isOnline: map['isOnline'] ?? false,
      lastSeen: map['lastSeen'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastSeen'])
          : DateTime.now(),
      accentColorHex: map['accentColorHex'] ?? '#FFE600',
    );
  }

  AppUser copyWith({
    String? displayName,
    String? avatarUrl,
    String? statusMessage,
    bool? isOnline,
    DateTime? lastSeen,
    String? accentColorHex,
  }) {
    return AppUser(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      statusMessage: statusMessage ?? this.statusMessage,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      accentColorHex: accentColorHex ?? this.accentColorHex,
    );
  }
}
