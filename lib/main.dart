import 'package:flutter/material.dart';
import 'core/services/chat_repository.dart';
import 'core/theme/brutalist_theme.dart';
import 'views/auth/login_view.dart';
import 'views/chat/channel_list_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize ChatRepository (Detects Firebase Initialization or Fallback)
  await ChatRepository.instance.initialize();

  runApp(const BrutalChatApp());
}

class BrutalChatApp extends StatelessWidget {
  const BrutalChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ChatRepository.instance,
      builder: (context, _) {
        final repo = ChatRepository.instance;
        return MaterialApp(
          title: 'TIDING PING',
          debugShowCheckedModeBanner: false,
          theme: BrutalistTheme.lightTheme(),
          home: repo.currentUser != null ? const ChannelListView() : const LoginView(),
        );
      },
    );
  }
}
