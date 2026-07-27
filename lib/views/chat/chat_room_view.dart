import 'package:flutter/material.dart';
import '../../core/models/channel_model.dart';
import '../../core/models/message_model.dart';
import '../../core/services/chat_repository.dart';
import '../../core/theme/brutalist_theme.dart';
import '../../widgets/brutalist_badge.dart';
import '../../widgets/brutalist_input.dart';
import '../../widgets/chat_bubble.dart';

class ChatRoomView extends StatefulWidget {
  final ChatChannel channel;

  const ChatRoomView({super.key, required this.channel});

  @override
  State<ChatRoomView> createState() => _ChatRoomViewState();
}

class _ChatRoomViewState extends State<ChatRoomView> {
  final _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();
    await ChatRepository.instance.sendMessage(widget.channel.id, text);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ChatRepository.instance;
    final currentUser = repo.currentUser;

    return Scaffold(
      backgroundColor: BrutalistColors.bgLight,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: Container(
          decoration: const BoxDecoration(
            color: BrutalistColors.surfaceLight,
            border: Border(
              bottom: BorderSide(color: BrutalistColors.borderBlack, width: 3.0),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: BrutalistColors.yellow,
                        border: Border.all(color: BrutalistColors.borderBlack, width: 2),
                      ),
                      child: const Icon(Icons.arrow_back, color: BrutalistColors.textBlack, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              widget.channel.name.toUpperCase(),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 18,
                                  ),
                            ),
                            const SizedBox(width: 8),
                            BrutalistBadge(
                              text: widget.channel.badgeTag,
                              fontSize: 9,
                              backgroundColor: BrutalistColors.cyan,
                            ),
                          ],
                        ),
                        Text(
                          widget.channel.description.isEmpty
                              ? '${widget.channel.memberIds.length} PARTICIPANTS // ACTIVE'
                              : widget.channel.description.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Messages Stream List
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: repo.getMessagesStream(widget.channel.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: BrutalistColors.borderBlack),
                  );
                }

                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const BrutalistBadge(
                          text: '[NO MESSAGES YET]',
                          backgroundColor: BrutalistColors.yellow,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'START THE CONVERSATION BELOW',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ],
                    ),
                  );
                }

                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12.0),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.senderId == currentUser?.uid;

                    return ChatBubble(
                      message: msg,
                      isMe: isMe,
                    );
                  },
                );
              },
            ),
          ),

          // Message Input Field Footer
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: const BoxDecoration(
              color: BrutalistColors.surfaceLight,
              border: Border(
                top: BorderSide(color: BrutalistColors.borderBlack, width: 3.0),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: BrutalistInput(
                      controller: _messageController,
                      hintText: 'TYPE MESSAGE...',
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      height: 52,
                      width: 52,
                      decoration: BoxDecoration(
                        color: BrutalistColors.yellow,
                        border: Border.all(color: BrutalistColors.borderBlack, width: 3.0),
                        boxShadow: const [
                          BoxShadow(
                            color: BrutalistColors.borderBlack,
                            offset: Offset(3, 3),
                          )
                        ],
                      ),
                      child: const Icon(
                        Icons.send,
                        color: BrutalistColors.borderBlack,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
