import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/chat_model.dart';
import '../repositories/chat_repository.dart';
import 'chat_detail_view.dart';

class ChatView extends ConsumerStatefulWidget {
  const ChatView({Key? key}) : super(key: key);

  @override
  ConsumerState<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ConsumerState<ChatView> {
  List<ConversationModel> _conversations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final list = await ref.read(chatRepositoryProvider).fetchConversations();
      setState(() { _conversations = list; _isLoading = false; });
    } catch (e) {
      setState(() { _error = e.toString().replaceFirst('Exception: ', ''); _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Pesan & Chat')),
      body: _isLoading
          ? const LoadingIndicator()
          : _error != null
              ? ErrorStateWidget(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  color: AppColors.primary,
                  child: _conversations.isEmpty
                      ? ListView(children: const [
                          SizedBox(height: 120),
                          Center(child: Column(children: [
                            Icon(Icons.chat_bubble_outline_rounded, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('Belum ada percakapan.', style: TextStyle(color: Colors.grey, fontSize: 16)),
                            SizedBox(height: 8),
                            Text('Mulai chat dari profil atau marketplace.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                          ])),
                        ])
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _conversations.length,
                          separatorBuilder: (_, __) => const Divider(height: 1, indent: 80),
                          itemBuilder: (context, index) {
                            final conv = _conversations[index];
                            final timeStr = conv.lastMessageAt != null
                                ? DateFormat('HH:mm').format(conv.lastMessageAt!.toLocal())
                                : '';
                            final hasUnread = !conv.lastMessageIsRead;

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              leading: AvatarWidget(
                                photoPath: conv.otherUser.profilePhotoPath,
                                name: conv.otherUser.name,
                                radius: 26,
                              ),
                              title: Text(conv.otherUser.name,
                                  style: TextStyle(fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600, fontSize: 15)),
                              subtitle: Text(
                                conv.lastMessage ?? 'Mulai percakapan...',
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                                  color: hasUnread ? (isDark ? Colors.white70 : Colors.black87)
                                      : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                ),
                              ),
                              trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Text(timeStr, style: TextStyle(
                                  fontSize: 11,
                                  color: hasUnread ? AppColors.primary : Colors.grey,
                                  fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
                                )),
                                if (hasUnread) ...[
                                  const SizedBox(height: 4),
                                  Container(width: 10, height: 10,
                                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                                ]
                              ]),
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(
                                    builder: (_) => ChatDetailView(
                                      conversationId: conv.id,
                                      otherUser: conv.otherUser,
                                    ))).then((_) => _load());
                              },
                            );
                          },
                        ),
                ),
    );
  }
}
