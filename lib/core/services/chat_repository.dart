import 'package:flutter/foundation.dart';
import 'firebase_service.dart';
import 'mock_service.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';
import '../models/channel_model.dart';

class ChatRepository extends ChangeNotifier {
  static final ChatRepository instance = ChatRepository._internal();
  ChatRepository._internal();

  final FirebaseService _firebaseService = FirebaseService();
  final MockService _mockService = MockService.instance;

  bool _isLiveFirebase = false;
  bool get isLiveFirebase => _isLiveFirebase;

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  Future<void> initialize() async {
    _isLiveFirebase = await FirebaseService.checkInitialization();
    if (!_isLiveFirebase) {
      if (kDebugMode) {
        print('⚡ [TIDING PING] Running in DEMO / FALLBACK Stream Mode (No Firebase Config).');
      }
    }
    notifyListeners();
  }

  // Auth Methods
  Future<AppUser> signIn(String email, String password) async {
    if (_isLiveFirebase) {
      final user = await _firebaseService.signInWithEmail(email, password);
      if (user != null) {
        _currentUser = user;
        notifyListeners();
        return user;
      }
      throw Exception('Failed to sign in with Firebase.');
    } else {
      _currentUser = await _mockService.signIn(email, password);
      notifyListeners();
      return _currentUser!;
    }
  }

  Future<AppUser> signUp(String email, String password, String name) async {
    if (_isLiveFirebase) {
      final user = await _firebaseService.signUpWithEmail(email, password, name);
      if (user != null) {
        _currentUser = user;
        notifyListeners();
        return user;
      }
      throw Exception('Failed to sign up with Firebase.');
    } else {
      _currentUser = await _mockService.signIn(email, password);
      _currentUser = _currentUser!.copyWith(displayName: name.toUpperCase());
      notifyListeners();
      return _currentUser!;
    }
  }

  Future<AppUser> signInGuest(String name) async {
    if (_isLiveFirebase) {
      final user = await _firebaseService.signInAnonymously(name);
      if (user != null) {
        _currentUser = user;
        notifyListeners();
        return user;
      }
      throw Exception('Failed to sign in guest with Firebase.');
    } else {
      _currentUser = await _mockService.signInGuest(name);
      notifyListeners();
      return _currentUser!;
    }
  }

  void signOut() {
    if (_isLiveFirebase) {
      _firebaseService.signOut();
    }
    _currentUser = null;
    notifyListeners();
  }

  void updateProfile(AppUser updatedUser) {
    _currentUser = updatedUser;
    if (_isLiveFirebase) {
      _firebaseService.saveUserProfile(updatedUser);
    }
    notifyListeners();
  }

  // Data Streams
  Stream<List<ChatChannel>> getChannelsStream() {
    if (_isLiveFirebase && _currentUser != null) {
      return _firebaseService.getChannelsStream(_currentUser!.uid);
    }
    return _mockService.getChannelsStream();
  }

  Stream<List<ChatMessage>> getMessagesStream(String channelId) {
    if (_isLiveFirebase) {
      return _firebaseService.getMessagesStream(channelId);
    }
    return _mockService.getMessagesStream(channelId);
  }

  // Messaging Actions
  Future<void> sendMessage(String channelId, String content) async {
    if (_currentUser == null) return;

    if (_isLiveFirebase) {
      final msg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        channelId: channelId,
        senderId: _currentUser!.uid,
        senderName: _currentUser!.displayName,
        senderAvatar: _currentUser!.avatarUrl,
        content: content,
        timestamp: DateTime.now(),
      );
      await _firebaseService.sendMessage(msg);
    } else {
      await _mockService.sendMessage(channelId, content, _currentUser!);
    }
  }

  Future<ChatChannel> createChannel(String name, String description, ChannelType type) async {
    if (_isLiveFirebase) {
      final ch = ChatChannel(
        id: 'ch_${DateTime.now().millisecondsSinceEpoch}',
        name: name.toUpperCase().replaceAll(' ', '_'),
        description: description,
        type: type,
        memberIds: [_currentUser?.uid ?? ''],
        badgeTag: type == ChannelType.direct ? '[DIRECT]' : '[GROUP]',
      );
      await _firebaseService.createChannel(ch);
      return ch;
    } else {
      return await _mockService.createChannel(name, description, type);
    }
  }
}
