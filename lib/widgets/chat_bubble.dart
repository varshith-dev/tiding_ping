import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/message_model.dart';
import '../theme/brutalist_theme.dart';
import 'brutalist_badge.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  final Function(String emoji)? onReactionSelected;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onReactionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final timeFormatted = DateFormat('HH:mm').format(message.timestamp);

    final bubbleBg = isMe ? BrutalistColors.cyan : BrutalistColors.surfaceLight;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      child: Column(
        crossAxisAlignment: isMe ? CrossAlignment.end : CrossAlignment.start,
        children: [
          // Sender Header Tag if not me
          if (!isMe) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: BrutalistColors.yellow,
                    border: Border.all(color: BrutalistColors.borderBlack, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      message.senderName.substring(0, 1).toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  message.senderName.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: BrutalistColors.textBlack,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],

          // Bubble Container
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: bubbleBg,
              border: Border.all(color: BrutalistColors.borderBlack, width: 3.0),
              boxShadow: [
                BoxShadow(
                  color: BrutalistColors.borderBlack,
                  offset: isMe ? const Offset(-3, 4) : const Offset(4, 4),
                  blurRadius: 0,
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAlignment.start,
              children: [
                Text(
                  message.content,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: BrutalistColors.textBlack,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  main: MainAxisAlignment.end,
                  children: [
                    BrutalistBadge(
                      text: timeFormatted,
                      backgroundColor: isMe ? BrutalistColors.yellow : BrutalistColors.bgLight,
                      fontSize: 9,
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.done_all, size: 14, color: BrutalistColors.borderBlack),
                    ],
                  ],
                ),

                // Reactions Strip
                if (message.reactions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: message.reactions.entries.map((entry) {
                      return BrutalistBadge(
                        text: '${entry.key} ${entry.value.split(',').length}',
                        backgroundColor: BrutalistColors.acidGreen,
                        fontSize: 10,
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
