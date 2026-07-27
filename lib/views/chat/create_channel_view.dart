import 'package:flutter/material.dart';
import '../../core/models/channel_model.dart';
import '../../core/services/chat_repository.dart';
import '../../core/theme/brutalist_theme.dart';
import '../../widgets/brutalist_badge.dart';
import '../../widgets/brutalist_button.dart';
import '../../widgets/brutalist_card.dart';
import '../../widgets/brutalist_input.dart';

class CreateChannelView extends StatefulWidget {
  const CreateChannelView({super.key});

  @override
  State<CreateChannelView> createState() => _CreateChannelViewState();
}

class _CreateChannelViewState extends State<CreateChannelView> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  ChannelType _selectedType = ChannelType.group;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _handleCreate() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      await ChatRepository.instance.createChannel(
        name,
        _descController.text.trim(),
        _selectedType,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating channel: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrutalistColors.bgLight,
      appBar: AppBar(
        title: const Text('CREATE CHANNEL'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAlignment.start,
          children: [
            BrutalistCard(
              title: 'NEW TERMINAL CHANNEL',
              headerTag: const BrutalistBadge(
                text: '[CONFIG]',
                backgroundColor: BrutalistColors.cyan,
              ),
              child: Column(
                crossAxisAlignment: CrossAlignment.start,
                children: [
                  BrutalistInput(
                    controller: _nameController,
                    hintText: 'CYBER_HUB',
                    label: 'CHANNEL NAME',
                    prefixIcon: const Icon(Icons.tag),
                  ),
                  const SizedBox(height: 16),

                  BrutalistInput(
                    controller: _descController,
                    hintText: 'Discussion on brutalist UI architecture...',
                    label: 'DESCRIPTION / TOPIC',
                    prefixIcon: const Icon(Icons.notes),
                  ),
                  const SizedBox(height: 20),

                  // Channel Type Selector
                  Text(
                    'CHANNEL TYPE',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedType = ChannelType.group),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _selectedType == ChannelType.group
                                  ? BrutalistColors.yellow
                                  : BrutalistColors.surfaceLight,
                              border: Border.all(color: BrutalistColors.borderBlack, width: 2.5),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.group),
                                const SizedBox(height: 4),
                                Text(
                                  'GROUP ROOM',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: BrutalistColors.textBlack,
                                        fontWeight: FontWeight.w900,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedType = ChannelType.direct),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _selectedType == ChannelType.direct
                                  ? BrutalistColors.acidGreen
                                  : BrutalistColors.surfaceLight,
                              border: Border.all(color: BrutalistColors.borderBlack, width: 2.5),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.person_pin),
                                const SizedBox(height: 4),
                                Text(
                                  'DIRECT CHAT',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: BrutalistColors.textBlack,
                                        fontWeight: FontWeight.w900,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  if (_isLoading)
                    const Center(child: CircularProgressIndicator(color: BrutalistColors.borderBlack))
                  else
                    BrutalistButton(
                      text: 'INITIALIZE CHANNEL',
                      backgroundColor: BrutalistColors.yellow,
                      icon: Icons.check_circle,
                      onPressed: _handleCreate,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
