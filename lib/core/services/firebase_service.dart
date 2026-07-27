import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';
import '../models/channel_model.dart';

class FirebaseService {
  static bool isFirebaseInitialized = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<bool> checkInitialization() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        isFirebaseInitialized = true;
        return true;
      }
      // Attempt init with default options if available
      await Firebase.initializeApp();
      isFirebaseInitialized = true;
      return true;
    } catch (e) {
      isFirebaseInitialized = false;
      return false;
    }
  }

  // Authentication
  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<AppUser?> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user != null) {
      return await getUserProfile(credential.user!.uid);
    }
    return null;
  }

  Future<AppUser?> signUpWithEmail(String email, String password, String displayName) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user != null) {
      final user = AppUser(
        uid: credential.user!.uid,
        email: email,
        displayName: displayName.toUpperCase(),
      );
      await saveUserProfile(user);
      return user;
    }
    return null;
  }

  Future<AppUser?> signInAnonymously(String name) async {
    final credential = await _auth.signInAnonymously();
    if (credential.user != null) {
      final user = AppUser(
        uid: credential.user!.uid,
        email: 'guest_${credential.user!.uid.substring(0, 5)}@brutal.chat',
        displayName: name.toUpperCase().isEmpty ? 'BRUTAL_GUEST' : name.toUpperCase(),
      );
      await saveUserProfile(user);
      return user;
    }
    return null;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // User Profile
  Future<void> saveUserProfile(AppUser user) async {
    await _firestore.collection('users').doc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }

  Future<AppUser?> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return AppUser.fromMap(doc.data()!);
    }
    return null;
  }

  // Streams
  Stream<List<ChatChannel>> getChannelsStream(String userId) {
    return _firestore
        .collection('channels')
        .where('memberIds', arrayContains: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ChatChannel.fromMap(doc.data())).toList());
  }

  Stream<List<ChatMessage>> getMessagesStream(String channelId) {
    return _firestore
        .collection('channels')
        .doc(channelId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ChatMessage.fromMap(doc.data())).toList());
  }

  // Actions
  Future<void> sendMessage(ChatMessage message) async {
    await _firestore
        .collection('channels')
        .doc(message.channelId)
        .collection('messages')
        .doc(message.id)
        .set(message.toMap());

    await _firestore.collection('channels').doc(message.channelId).update({
      'lastMessage': message.content,
      'lastMessageTime': message.timestamp.millisecondsSinceEpoch,
    });
  }

  Future<void> createChannel(ChatChannel channel) async {
    await _firestore.collection('channels').doc(channel.id).set(channel.toMap());
  }
}
