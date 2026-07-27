import 'package:flutter/material.dart';
import '../../core/services/chat_repository.dart';
import '../../core/theme/brutalist_theme.dart';
import '../../widgets/brutalist_badge.dart';
import '../../widgets/brutalist_button.dart';
import '../../widgets/brutalist_card.dart';
import '../../widgets/brutalist_input.dart';
import '../auth/login_view.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _nameController = TextEditingController();
  final _statusController = TextEditingController();
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    final user = ChatRepository.instance.currentUser;
    if (user != null) {
      _nameController.text = user.displayName;
      _statusController.text = user.statusMessage;
      _isOnline = user.isOnline;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    final repo = ChatRepository.instance;
    final currentUser = repo.currentUser;
    if (currentUser == null) return;

    final updated = currentUser.copyWith(
      displayName: _nameController.text.trim().toUpperCase(),
      statusMessage: _statusController.text.trim(),
      isOnline: _isOnline,
    );

    repo.updateProfile(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('PROFILE UPDATED SUCCESSFULLY'),
        backgroundColor: BrutalistColors.borderBlack,
      ),
    );
  }

  void _handleSignOut() {
    ChatRepository.instance.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginView()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = ChatRepository.instance;
    final currentUser = repo.currentUser;

    return Scaffold(
      backgroundColor: BrutalistColors.bgLight,
      appBar: AppBar(
        title: const Text('USER PROFILE'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: BrutalistBadge(
              text: repo.isLiveFirebase ? '[FIREBASE LIVE]' : '[DEMO STREAM]',
              backgroundColor: repo.isLiveFirebase ? BrutalistColors.acidGreen : BrutalistColors.cyan,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // User Avatar Card
            BrutalistCard(
              backgroundColor: BrutalistColors.yellow,
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: BrutalistColors.surfaceLight,
                      border: Border.all(color: BrutalistColors.borderBlack, width: 3.0),
                    ),
                    child: Center(
                      child: Text(
                        (currentUser?.displayName ?? 'A').substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: BrutalistColors.textBlack,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAlignment.start,
                      children: [
                        Text(
                          currentUser?.displayName ?? 'UNKNOWN',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontSize: 20,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentUser?.email ?? 'no-email',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: BrutalistColors.textBlack,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Profile Edit Options
            BrutalistCard(
              title: 'AGENT IDENTITY SETTINGS',
              headerTag: const BrutalistBadge(text: '[EDIT]'),
              child: Column(
                children: [
                  BrutalistInput(
                    controller: _nameController,
                    hintText: 'CYPHER_PUNK',
                    label: 'DISPLAY NAME',
                  ),
                  const SizedBox(height: 16),

                  BrutalistInput(
                    controller: _statusController,
                    hintText: 'HIGH CONTRAST ONLY',
                    label: 'STATUS BADGE MESSAGE',
                  ),
                  const SizedBox(height: 20),

                  // Online Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'PRESENCE STATUS',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _isOnline = !_isOnline),
                        child: BrutalistBadge(
                          text: _isOnline ? '[ONLINE]' : '[OFFLINE]',
                          backgroundColor: _isOnline ? BrutalistColors.acidGreen : BrutalistColors.crimson,
                          textColor: _isOnline ? BrutalistColors.textBlack : BrutalistColors.textWhite,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  BrutalistButton(
                    text: 'SAVE CHANGES',
                    backgroundColor: BrutalistColors.acidGreen,
                    icon: Icons.save,
                    onPressed: _saveProfile,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Firebase System Status Card
            BrutalistCard(
              backgroundColor: BrutalistColors.surfaceLight,
              title: 'BACKEND SYSTEM STATUS',
              child: Column(
                crossAxisAlignment: CrossAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.dns, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        repo.isLiveFirebase
                            ? 'CONNECTED TO FIREBASE CLOUD'
                            : 'RUNNING IN DEMO FALLBACK STREAM',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    repo.isLiveFirebase
                        ? 'Real-time updates via Cloud Firestore & Auth are active.'
                        : 'Place google-services.json in android/app to link live Firebase project.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: BrutalistColors.textMuted,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Sign Out Button
            BrutalistButton(
              text: 'DISCONNECT / LOG OUT',
              backgroundColor: BrutalistColors.crimson,
              textColor: BrutalistColors.textWhite,
              icon: Icons.logout,
              onPressed: _handleSignOut,
            ),
          ],
        ),
      ),
    );
  }
}
