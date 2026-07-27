import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';
import '../models/channel_model.dart';

class MockService {
  static final MockService instance = MockService._internal();
  MockService._internal() {
    _initSampleData();
  }

  AppUser? currentUser;
  
  final List<ChatChannel> _channels = [];
  final Map<String, List<ChatMessage>> _messages = {};
  final List<AppUser> _allUsers = [];

  final _channelsController = StreamController<List<ChatChannel>>.broadcast();
  final Map<String, StreamController<List<ChatMessage>>> _messageControllers = {};

  void _initSampleData() {
    // Sample Users
    final u1 = AppUser(
      uid: 'user_cypher',
      email: 'cypher@brutal.chat',
      displayName: 'CYPHER_PUNK',
      statusMessage: 'ENCRYPT EVERYTHING // NEO BRUTAL',
      isOnline: true,
      accentColorHex: '#FFE600',
    );
    final u2 = AppUser(
      uid: 'user_vortex',
      email: 'vortex@brutal.chat',
      displayName: 'VORTEX_CORE',
      statusMessage: 'HIGH CONTRAST ONLY',
      isOnline: true,
      accentColorHex: '#00E5FF',
    );
    final u3 = AppUser(
      uid: 'user_glitch',
      email: 'glitch@brutal.chat',
      displayName: 'GLITCH_GHOST',
      statusMessage: 'AFK BUILDS',
      isOnline: false,
      accentColorHex: '#FF2A54',
    );
    _allUsers.addAll([u1, u2, u3]);

    // Sample Channels
    final c1 = ChatChannel(
      id: 'channel_general',
      name: 'GENERAL_DEV',
      description: 'Main Brutalist discussion floor',
      type: ChannelType.group,
      memberIds: ['user_cypher', 'user_vortex', 'user_glitch', 'demo_user'],
      lastMessage: 'Check out the new 3px hard border components!',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
      badgeTag: '[MAIN]',
      colorHex: '#FFE600',
      unreadCount: 2,
    );

    final c2 = ChatChannel(
      id: 'channel_design',
      name: 'BRUTALISM_DESIGNS',
      description: 'Bold typography & unblurred shadows',
      type: ChannelType.group,
      memberIds: ['user_cypher', 'user_vortex', 'demo_user'],
      lastMessage: 'Monochrome grids combined with electric yellow accent = perfection.',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
      badgeTag: '[UI/UX]',
      colorHex: '#00E5FF',
      unreadCount: 0,
    );

    final c3 = ChatChannel(
      id: 'channel_dm_vortex',
      name: 'VORTEX_CORE',
      description: 'Direct Encrypted Channel',
      type: ChannelType.direct,
      memberIds: ['user_vortex', 'demo_user'],
      lastMessage: 'Hey! Firebase backend fallback is running smoothly.',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 18)),
      badgeTag: '[DIRECT]',
      colorHex: '#A3FF00',
      unreadCount: 1,
    );

    _channels.addAll([c1, c2, c3]);

    // Sample Messages
    _messages['channel_general'] = [
      ChatMessage(
        id: 'm1',
        channelId: 'channel_general',
        senderId: 'user_cypher',
        senderName: 'CYPHER_PUNK',
        content: 'WELCOME TO TIDING PING. Designed with raw typography and hard offsets.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        reactions: {'⚡': 'CYPHER_PUNK, VORTEX_CORE'},
      ),
      ChatMessage(
        id: 'm2',
        channelId: 'channel_general',
        senderId: 'user_vortex',
        senderName: 'VORTEX_CORE',
        content: 'Check out the new 3px hard border components!',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        reactions: {'🔥': 'GLITCH_GHOST'},
      ),
    ];

    _messages['channel_design'] = [
      ChatMessage(
        id: 'm3',
        channelId: 'channel_design',
        senderId: 'user_cypher',
        senderName: 'CYPHER_PUNK',
        content: 'Monochrome grids combined with electric yellow accent = perfection.',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ];

    _messages['channel_dm_vortex'] = [
      ChatMessage(
        id: 'm4',
        channelId: 'channel_dm_vortex',
        senderId: 'user_vortex',
        senderName: 'VORTEX_CORE',
        content: 'Hey! Firebase backend fallback is running smoothly.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 18)),
      ),
    ];
  }

  // Auth simulation
  Future<AppUser> signIn(String email, String password) async {
    final user = AppUser(
      uid: 'user_${const Uuid().v4().substring(0, 6)}',
      email: email,
      displayName: email.split('@').first.toUpperCase(),
      accentColorHex: '#FFE600',
    );
    currentUser = user;
    if (!_channels.any((c) => c.memberIds.contains(user.uid))) {
      for (var c in _channels) {
        c.memberIds.add(user.uid);
      }
    }
    return user;
  }

  Future<AppUser> signInGuest(String name) async {
    final user = AppUser(
      uid: 'guest_${const Uuid().v4().substring(0, 6)}',
      email: 'guest@brutal.chat',
      displayName: name.trim().isEmpty ? 'GUEST_AGENT' : name.trim().toUpperCase(),
      accentColorHex: '#00E5FF',
    );
    currentUser = user;
    for (var c in _channels) {
      if (!c.memberIds.contains(user.uid)) {
        c.memberIds.add(user.uid);
      }
    }
    return user;
  }

  Stream<List<ChatChannel>> getChannelsStream() {
    Future.microtask(() => _channelsController.add(List.from(_channels)));
    return _channelsController.stream;
  }

  Stream<List<ChatMessage>> getMessagesStream(String channelId) {
    if (!_messageControllers.containsKey(channelId)) {
      _messageControllers[channelId] = StreamController<List<ChatMessage>>.broadcast();
    }
    final msgs = _messages[channelId] ?? [];
    Future.microtask(() => _messageControllers[channelId]!.add(List.from(msgs)));
    return _messageControllers[channelId]!.stream;
  }

  Future<void> sendMessage(String channelId, String content, AppUser sender) async {
    final msg = ChatMessage(
      id: const Uuid().v4(),
      channelId: channelId,
      senderId: sender.uid,
      senderName: sender.displayName,
      content: content,
      timestamp: DateTime.now(),
    );

    if (!_messages.containsKey(channelId)) {
      _messages[channelId] = [];
    }
    _messages[channelId]!.add(msg);

    if (_messageControllers.containsKey(channelId)) {
      _messageControllers[channelId]!.add(List.from(_messages[channelId]!));
    }

    // Update channel preview
    final chIdx = _channels.indexWhere((c) => c.id == channelId);
    if (chIdx != -1) {
      final old = _channels[chIdx];
      _channels[chIdx] = ChatChannel(
        id: old.id,
        name: old.name,
        description: old.description,
        type: old.type,
        memberIds: old.memberIds,
        adminIds: old.adminIds,
        lastMessage: content,
        lastMessageTime: DateTime.now(),
        badgeTag: old.badgeTag,
        colorHex: old.colorHex,
        unreadCount: old.unreadCount,
      );
      _channelsController.add(List.from(_channels));
    }

    // Auto-reply bot response in demo mode after 2 seconds
    _triggerBotReply(channelId);
  }

  void _triggerBotReply(String channelId) {
    Timer(const Duration(seconds: 2), () {
      final botMsg = ChatMessage(
        id: const Uuid().v4(),
        channelId: channelId,
        senderId: 'user_vortex',
        senderName: 'VORTEX_CORE',
        content: 'ACK // Received via Brutalist Realtime Stream Engine!',
        timestamp: DateTime.now(),
        reactions: {'⚡': 'VORTEX_CORE'},
      );

      if (!_messages.containsKey(channelId)) _messages[channelId] = [];
      _messages[channelId]!.add(botMsg);

      if (_messageControllers.containsKey(channelId)) {
        _messageControllers[channelId]!.add(List.from(_messages[channelId]!));
      }
    });
  }

  Future<ChatChannel> createChannel(String name, String description, ChannelType type) async {
    final newCh = ChatChannel(
      id: 'channel_${const Uuid().v4().substring(0, 6)}',
      name: name.toUpperCase().replaceAll(' ', '_'),
      description: description,
      type: type,
      memberIds: [currentUser?.uid ?? 'guest_agent', 'user_cypher', 'user_vortex'],
      lastMessage: 'Channel created.',
      lastMessageTime: DateTime.now(),
      badgeTag: type == ChannelType.direct ? '[DIRECT]' : '[NEW]',
      colorHex: type == ChannelType.direct ? '#A3FF00' : '#FF2A54',
    );
    _channels.insert(0, newCh);
    _messages[newCh.id] = [];
    _channelsController.add(List.from(_channels));
    return newCh;
  }
}
