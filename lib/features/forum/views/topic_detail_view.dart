import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/forum_model.dart';
import '../repositories/forum_repository.dart';
import '../providers/forum_provider.dart';

class TopicDetailView extends ConsumerStatefulWidget {
  final int topicId;

  const TopicDetailView({Key? key, required this.topicId}) : super(key: key);

  @override
  ConsumerState<TopicDetailView> createState() => _TopicDetailViewState();
}

class _TopicDetailViewState extends ConsumerState<TopicDetailView> {
  final _replyController = TextEditingController();
  ForumTopicModel? _topic;
  bool _isLoading = true;
  bool _isSending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTopicDetails();
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _loadTopicDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final topic = await ref.read(forumRepositoryProvider).fetchTopicDetails(widget.topicId);
      setState(() {
        _topic = topic;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _submitReply() async {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSending = true);

    try {
      final newReply = await ref.read(forumRepositoryProvider).createReply(
            topicId: widget.topicId,
            content: text,
          );

      setState(() {
        if (_topic != null) {
          _topic = _topic!.copyWith(
            replies: [..._topic!.replies, newReply],
            repliesCount: _topic!.repliesCount + 1,
          );
        }
        _replyController.clear();
        _isSending = false;
      });

      // Synchronize back to forum home replies count
      ref.read(forumProvider.notifier).incrementTopicRepliesCount(widget.topicId);
    } catch (e) {
      setState(() => _isSending = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengirim balasan: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Diskusi'),
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : _error != null
              ? ErrorStateWidget(message: _error!, onRetry: _loadTopicDetails)
              : _topic == null
                  ? const Center(child: Text('Diskusi tidak ditemukan'))
                  : Column(
                      children: [
                        // Discussion Content & List of Replies
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Category Tag
                                if (_topic!.category != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      _topic!.category!.name,
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 12),

                                // Title
                                Text(
                                  _topic!.title,
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Author Card
                                Row(
                                  children: [
                                    AvatarWidget(
                                      photoPath: _topic!.user.profilePhotoPath,
                                      name: _topic!.user.name,
                                      radius: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _topic!.user.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${_topic!.user.jurusan} • ${DateFormat('dd MMM yyyy, HH:mm', 'id').format(_topic!.createdAt.toLocal())}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark
                                                  ? AppColors.textSecondaryDark
                                                  : AppColors.textSecondaryLight,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Body Content
                                Text(
                                  _topic!.content,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 24),

                                const Divider(),
                                const SizedBox(height: 12),

                                // Replies Header
                                Row(
                                  children: [
                                    const Icon(Icons.mode_comment_outlined, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Balasan (${_topic!.repliesCount})',
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Replies List
                                if (_topic!.replies.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 40),
                                    child: Center(
                                      child: Text(
                                        'Belum ada balasan.\nBerikan tanggapan pertama Anda!',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ),
                                  )
                                else
                                  ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: _topic!.replies.length,
                                    itemBuilder: (context, index) {
                                      final reply = _topic!.replies[index];
                                      final replyTime = DateFormat('dd MMM, HH:mm', 'id')
                                          .format(reply.createdAt.toLocal());

                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 16),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: isDark 
                                              ? AppColors.surfaceDark 
                                              : Colors.grey.shade50,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: isDark 
                                                ? AppColors.borderDark 
                                                : Colors.grey.shade200,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // Reply Header
                                            Row(
                                              children: [
                                                AvatarWidget(
                                                  photoPath: reply.user.profilePhotoPath,
                                                  name: reply.user.name,
                                                  radius: 14,
                                                  fontSize: 10,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        reply.user.name,
                                                        style: const TextStyle(
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 12.5,
                                                        ),
                                                      ),
                                                      Text(
                                                        '${reply.user.jurusan} • $replyTime',
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          color: isDark
                                                              ? AppColors.textSecondaryDark
                                                              : AppColors.textSecondaryLight,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              reply.content,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),

                        // Quick Reply Input Bar
                        Container(
                          padding: EdgeInsets.only(
                            left: 16,
                            right: 16,
                            top: 8,
                            bottom: MediaQuery.of(context).viewInsets.bottom + 8,
                          ),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.surfaceDark : Colors.white,
                            border: Border(
                              top: BorderSide(
                                color: isDark ? AppColors.borderDark : AppColors.borderLight,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _replyController,
                                  maxLines: null,
                                  textCapitalization: TextCapitalization.sentences,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Tulis balasan Anda...',
                                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: _isSending ? null : _submitReply,
                                icon: _isSending
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                      )
                                    : const Icon(
                                        Icons.send_rounded,
                                        color: AppColors.primary,
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
    );
  }
}
