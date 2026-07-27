import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/models/channel_model.dart';
import '../../core/services/chat_repository.dart';
import '../../core/theme/brutalist_theme.dart';
import '../../widgets/brutalist_badge.dart';
import '../../widgets/brutalist_card.dart';
import '../../widgets/brutalist_input.dart';
import '../profile/profile_view.dart';
import 'chat_room_view.dart';
import 'create_channel_view.dart';
import '../auth/login_view.dart';

class ChannelListView extends StatefulWidget {
  const ChannelListView({super.key});

  @override
  State<ChannelListView> createState() => _ChannelListViewState();
}

class _ChannelListViewState extends State<ChannelListView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ChatRepository.instance;
    final currentUser = repo.currentUser;

    if (currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginView()),
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: BrutalistColors.bgLight,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          decoration: const BoxDecoration(
            color: BrutalistColors.yellow,
            border: Border(
              bottom: BorderSide(color: BrutalistColors.borderBlack, width: 3.0),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAlignment.start,
                    children: [
                      Text(
                        'TIDING PING',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                            ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: BrutalistColors.acidGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            currentUser.displayName,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: BrutalistColors.textBlack,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      BrutalistBadge(
                        text: repo.isLiveFirebase ? '[LIVE]' : '[DEMO]',
                        backgroundColor: repo.isLiveFirebase ? BrutalistColors.acidGreen : BrutalistColors.cyan,
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ProfileView()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: BrutalistColors.surfaceLight,
                            border: Border.all(color: BrutalistColors.borderBlack, width: 2.5),
                            boxShadow: const [
                              BoxShadow(color: BrutalistColors.borderBlack, offset: Offset(2, 2))
                            ],
                          ),
                          child: const Icon(Icons.person, color: BrutalistColors.textBlack, size: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Search & Action Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: BrutalistInput(
              controller: _searchController,
              hintText: 'SEARCH CHANNELS...',
              prefixIcon: const Icon(Icons.search, color: BrutalistColors.borderBlack),
              onChanged: (val) {
                setState(() => _searchQuery = val.trim().toLowerCase());
              },
            ),
          ),

          // Channel Stream List
          Expanded(
            child: StreamBuilder<List<ChatChannel>>(
              stream: repo.getChannelsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: BrutalistColors.borderBlack),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('ERROR LOADING CHANNELS: ${snapshot.error}'),
                  );
                }

                final channels = (snapshot.data ?? [])
                    .where((c) => c.name.toLowerCase().contains(_searchQuery))
                    .toList();

                if (channels.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const BrutalistBadge(
                          text: '[NO CHANNELS FOUND]',
                          backgroundColor: BrutalistColors.crimson,
                          textColor: BrutalistColors.textWhite,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'TAP "+" TO CREATE A NEW CHAT ROOM',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  itemCount: channels.length,
                  itemBuilder: (context, index) {
                    final channel = channels[index];
                    final timeStr = DateFormat('HH:mm').format(channel.lastMessageTime);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: BrutalistCard(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ChatRoomView(channel: channel),
                            ),
                          );
                        },
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            // Channel Type Avatar
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: Color(int.parse(
                                  channel.colorHex.replaceAll('#', '0xFF'),
                                )),
                                border: Border.all(color: BrutalistColors.borderBlack, width: 2.5),
                              ),
                              child: Center(
                                child: Text(
                                  channel.type == ChannelType.direct ? '@' : '#',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: BrutalistColors.borderBlack,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          channel.name.toUpperCase(),
                                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w900,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      BrutalistBadge(
                                        text: channel.badgeTag,
                                        fontSize: 9,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    channel.lastMessage.isEmpty
                                        ? 'No messages yet'
                                        : channel.lastMessage,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: BrutalistColors.textMuted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Time & Unread Badge
                            Column(
                              crossAxisAlignment: CrossAlignment.end,
                              children: [
                                Text(
                                  timeStr,
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                      ),
                                ),
                                if (channel.unreadCount > 0) ...[
                                  const SizedBox(height: 4),
                                  BrutalistBadge(
                                    text: '${channel.unreadCount}',
                                    backgroundColor: BrutalistColors.crimson,
                                    textColor: BrutalistColors.textWhite,
                                    fontSize: 10,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateChannelView()),
          );
        },
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: BrutalistColors.yellow,
            border: Border.all(color: BrutalistColors.borderBlack, width: 3.5),
            boxShadow: const [
              BoxShadow(
                color: BrutalistColors.borderBlack,
                offset: Offset(4, 4),
                blurRadius: 0,
              )
            ],
          ),
          child: const Icon(Icons.add, size: 36, color: BrutalistColors.borderBlack),
        ),
      ),
    );
  }
}
