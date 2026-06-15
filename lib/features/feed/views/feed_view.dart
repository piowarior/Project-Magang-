import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/post_model.dart';
import '../providers/feed_provider.dart';
import 'create_post_view.dart';
import 'comments_view.dart';

class FeedView extends ConsumerStatefulWidget {
  const FeedView({Key? key}) : super(key: key);

  @override
  ConsumerState<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends ConsumerState<FeedView> {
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
      ref.read(feedProvider.notifier).fetchFeed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedProvider);
    final currentUser = ref.watch(authProvider).user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Connect Feed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(feedProvider.notifier).fetchFeed(refresh: true),
          ),
        ],
      ),
      body: feedState.isLoading
          ? const LoadingIndicator()
          : feedState.error != null
              ? ErrorStateWidget(
                  message: feedState.error!,
                  onRetry: () => ref.read(feedProvider.notifier).fetchFeed(refresh: true),
                )
              : RefreshIndicator(
                  onRefresh: () => ref.read(feedProvider.notifier).fetchFeed(refresh: true),
                  color: AppColors.primary,
                  child: feedState.posts.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 100),
                            Center(
                              child: Text(
                                'Belum ada postingan feed.\nJadilah yang pertama menulis sesuatu!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          itemCount: feedState.posts.length + 1,
                          itemBuilder: (context, index) {
                            if (index == feedState.posts.length) {
                              return feedState.hasMore
                                  ? const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 16.0),
                                      child: LoadingIndicator(size: 30),
                                    )
                                  : const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 24.0),
                                      child: Center(
                                        child: Text(
                                          'Semua postingan telah dimuat',
                                          style: TextStyle(color: Colors.grey, fontSize: 13),
                                        ),
                                      ),
                                    );
                            }

                            final post = feedState.posts[index];
                            return _buildPostCard(context, post, currentUser);
                          },
                        ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreatePostView()),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_comment_rounded),
      ),
    );
  }

  Widget _buildPostCard(BuildContext context, PostModel post, currentUser) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isOwner = currentUser?.id == post.userId;
    final isAdmin = currentUser?.role == 'admin';
    final isLiked = currentUser != null ? post.isLikedBy(currentUser.id) : false;
    
    final formattedDate = DateFormat('dd MMM yyyy, HH:mm', 'id').format(post.createdAt.toLocal());

    // Image URL resolution
    String? imageUrl;
    if (post.imagePath != null) {
      imageUrl = post.imagePath!.startsWith('http') 
          ? post.imagePath 
          : '${ApiEndpoints.storageUrl}${post.imagePath}';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header Info
            Row(
              children: [
                AvatarWidget(
                  photoPath: post.user.profilePhotoPath,
                  name: post.user.name,
                  radius: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.user.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${post.user.jurusan} • $formattedDate',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isOwner || isAdmin)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'delete') {
                        _confirmDelete(context, post.id);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, color: AppColors.error),
                            SizedBox(width: 8),
                            Text('Hapus Postingan', style: TextStyle(color: AppColors.error)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Content text
            Text(
              post.content,
              style: const TextStyle(fontSize: 14.5, height: 1.4),
            ),
            const SizedBox(height: 12),

            // Attached Image if exists
            if (imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 300),
                  width: double.infinity,
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    placeholder: (context, url) => Container(
                      height: 200,
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      child: const LoadingIndicator(size: 30),
                    ),
                    errorWidget: (context, url, error) => const SizedBox.shrink(),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            if (imageUrl != null) const SizedBox(height: 16),

            const Divider(height: 1),
            const SizedBox(height: 8),

            // Interactions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Like Button
                IconButton(
                  onPressed: () {
                    ref.read(feedProvider.notifier).toggleLike(post.id);
                  },
                  icon: Row(
                    children: [
                      Icon(
                        isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: isLiked ? AppColors.error : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        post.likesCount.toString(),
                        style: TextStyle(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),

                // Comment Button
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CommentsView(post: post),
                      ),
                    );
                  },
                  icon: Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        post.commentsCount.toString(),
                        style: TextStyle(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, int postId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Postingan?'),
        content: const Text('Apakah Anda yakin ingin menghapus postingan ini secara permanen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await ref.read(feedProvider.notifier).deletePost(postId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Postingan berhasil dihapus' : 'Gagal menghapus postingan'),
            backgroundColor: success ? AppColors.success : AppColors.error,
          ),
        );
      }
    }
  }
}
