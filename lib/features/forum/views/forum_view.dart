import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/forum_model.dart';
import '../providers/forum_provider.dart';
import 'create_topic_view.dart';
import 'topic_detail_view.dart';

class ForumView extends ConsumerStatefulWidget {
  const ForumView({Key? key}) : super(key: key);

  @override
  ConsumerState<ForumView> createState() => _ForumViewState();
}

class _ForumViewState extends ConsumerState<ForumView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(forumProvider.notifier).fetchTopics();
    }
  }

  @override
  Widget build(BuildContext context) {
    final forumState = ref.watch(forumProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Forum Diskusi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(forumProvider.notifier).initForum(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Tab List
          if (forumState.categories.isNotEmpty)
            SizedBox(
              height: 54,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: forumState.categories.length,
                itemBuilder: (context, index) {
                  final cat = forumState.categories[index];
                  final isSelected = forumState.selectedCategoryId == cat.id;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        cat.name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                      onSelected: (_) {
                        ref.read(forumProvider.notifier).selectCategory(cat.id);
                      },
                    ),
                  );
                },
              ),
            ),

          const Divider(height: 1),

          // Main list container
          Expanded(
            child: forumState.isLoading
                ? const LoadingIndicator()
                : forumState.error != null
                    ? ErrorStateWidget(
                        message: forumState.error!,
                        onRetry: () => ref.read(forumProvider.notifier).fetchTopics(refresh: true),
                      )
                    : RefreshIndicator(
                        onRefresh: () => ref.read(forumProvider.notifier).fetchTopics(refresh: true),
                        color: AppColors.primary,
                        child: forumState.topics.isEmpty
                            ? ListView(
                                children: const [
                                  SizedBox(height: 100),
                                  Center(
                                    child: Text(
                                      'Belum ada topik diskusi di kategori ini.\nJadilah yang pertama membuka obrolan!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.all(16.0),
                                itemCount: forumState.topics.length + 1,
                                itemBuilder: (context, index) {
                                  if (index == forumState.topics.length) {
                                    return forumState.hasMore
                                        ? const Padding(
                                            padding: EdgeInsets.symmetric(vertical: 16.0),
                                            child: LoadingIndicator(size: 30),
                                          )
                                        : const SizedBox.shrink();
                                  }

                                  final topic = forumState.topics[index];
                                  return _buildTopicCard(context, topic);
                                },
                              ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (forumState.categories.isNotEmpty) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CreateTopicView(categories: forumState.categories),
              ),
            );
          }
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTopicCard(BuildContext context, ForumTopicModel topic) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final formattedDate = DateFormat('dd MMM yyyy, HH:mm', 'id').format(topic.createdAt.toLocal());

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TopicDetailView(topicId: topic.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Topic Title
              Text(
                topic.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),

              // Content snippet
              Text(
                topic.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),

              const Divider(height: 1),
              const SizedBox(height: 12),

              // Footer: Author & Replies Count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      AvatarWidget(
                        photoPath: topic.user.profilePhotoPath,
                        name: topic.user.name,
                        radius: 12,
                        fontSize: 9,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${topic.user.name} • $formattedDate',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                  
                  // Reply bubble counter
                  Row(
                    children: [
                      Icon(
                        Icons.mode_comment_outlined,
                        size: 16,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        topic.repliesCount.toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
