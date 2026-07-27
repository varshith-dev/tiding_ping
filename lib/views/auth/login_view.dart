import 'package:flutter/material.dart';
import '../../core/services/chat_repository.dart';
import '../../core/theme/brutalist_theme.dart';
import '../../widgets/brutalist_button.dart';
import '../../widgets/brutalist_card.dart';
import '../../widgets/brutalist_input.dart';
import '../../widgets/brutalist_badge.dart';
import '../chat/channel_list_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  
  bool _isSignUp = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_isSignUp) {
        if (_nameController.text.trim().isEmpty) {
          throw Exception('Please enter a display name.');
        }
        await ChatRepository.instance.signUp(
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _nameController.text.trim(),
        );
      } else {
        await ChatRepository.instance.signIn(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      }
      _navigateToHome();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGuestLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await ChatRepository.instance.signInGuest(
        _nameController.text.trim().isEmpty ? 'AGENT_007' : _nameController.text.trim(),
      );
      _navigateToHome();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ChannelListView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = ChatRepository.instance;

    return Scaffold(
      backgroundColor: BrutalistColors.bgLight,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAlignment.start,
              children: [
                // Header Banner
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: BrutalistColors.yellow,
                        border: Border.all(color: BrutalistColors.borderBlack, width: 3),
                        boxShadow: const [
                          BoxShadow(color: BrutalistColors.borderBlack, offset: Offset(3, 3))
                        ],
                      ),
                      child: Text(
                        'v1.0.0',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    const SizedBox(width: 10),
                    BrutalistBadge(
                      text: repo.isLiveFirebase ? '[FIREBASE LIVE]' : '[DEMO STREAM MODE]',
                      backgroundColor: repo.isLiveFirebase ? BrutalistColors.acidGreen : BrutalistColors.cyan,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                Text(
                  'TIDING\nPING.',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 48,
                        height: 0.9,
                        letterSpacing: -2.0,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'RAW. HIGH CONTRAST. REALTIME.',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: BrutalistColors.textMuted,
                      ),
                ),
                const SizedBox(height: 32),

                // Form Card
                BrutalistCard(
                  backgroundColor: BrutalistColors.surfaceLight,
                  title: _isSignUp ? 'CREATE ACCOUNT' : 'SYSTEM LOGIN',
                  headerTag: BrutalistBadge(
                    text: _isSignUp ? '[SIGN UP]' : '[LOG IN]',
                    backgroundColor: _isSignUp ? BrutalistColors.crimson : BrutalistColors.yellow,
                    textColor: _isSignUp ? BrutalistColors.textWhite : BrutalistColors.textBlack,
                  ),
                  child: Column(
                    children: [
                      if (_errorMessage != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: BrutalistColors.crimson,
                            border: Border.all(color: BrutalistColors.borderBlack, width: 2),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (_isSignUp) ...[
                        BrutalistInput(
                          controller: _nameController,
                          hintText: 'CYPHER_PUNK',
                          label: 'DISPLAY NAME',
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        const SizedBox(height: 16),
                      ],

                      BrutalistInput(
                        controller: _emailController,
                        hintText: 'agent@brutal.chat',
                        label: 'EMAIL ADDRESS',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                      const SizedBox(height: 16),

                      BrutalistInput(
                        controller: _passwordController,
                        hintText: '••••••••••••',
                        label: 'PASSWORD',
                        obscureText: true,
                        prefixIcon: const Icon(Icons.lock_outline),
                      ),
                      const SizedBox(height: 24),

                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: CircularProgressIndicator(color: BrutalistColors.borderBlack),
                        )
                      else ...[
                        BrutalistButton(
                          text: _isSignUp ? 'REGISTER ACCOUNT' : 'ACCESS TERMINAL',
                          backgroundColor: BrutalistColors.yellow,
                          icon: Icons.arrow_forward,
                          onPressed: _handleAuth,
                        ),
                        const SizedBox(height: 12),
                        BrutalistButton(
                          text: 'INSTANT GUEST ACCESS',
                          backgroundColor: BrutalistColors.cyan,
                          icon: Icons.flash_on,
                          onPressed: _handleGuestLogin,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Toggle Sign Up / Login
                GestureDetector(
                  onTap: () => setState(() => _isSignUp = !_isSignUp),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: BrutalistColors.surfaceLight,
                        border: Border.all(color: BrutalistColors.borderBlack, width: 2),
                      ),
                      child: Text(
                        _isSignUp
                            ? 'ALREADY HAVE AN ACCOUNT? LOG IN'
                            : 'NEED AN ACCOUNT? REGISTER NOW',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              decoration: TextDecoration.underline,
                              fontSize: 12,
                            ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
