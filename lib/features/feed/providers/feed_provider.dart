import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/post_model.dart';
import '../repositories/feed_repository.dart';

class FeedState {
  final List<PostModel> posts;
  final int currentPage;
  final bool hasMore;
  final bool isLoading;
  final bool isMoreLoading;
  final String? error;

  FeedState({
    this.posts = const [],
    this.currentPage = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.isMoreLoading = false,
    this.error,
  });

  FeedState copyWith({
    List<PostModel>? posts,
    int? currentPage,
    bool? hasMore,
    bool? isLoading,
    bool? isMoreLoading,
    String? error,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isMoreLoading: isMoreLoading ?? this.isMoreLoading,
      error: error,
    );
  }
}

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>((ref) {
  final repository = ref.read(feedRepositoryProvider);
  return FeedNotifier(repository, ref);
});

class FeedNotifier extends StateNotifier<FeedState> {
  final FeedRepository _repository;
  final Ref _ref;

  FeedNotifier(this._repository, this._ref) : super(FeedState()) {
    fetchFeed(refresh: true);
  }

  Future<void> fetchFeed({bool refresh = false}) async {
    if (state.isLoading || state.isMoreLoading) return;

    if (refresh) {
      state = state.copyWith(isLoading: true, currentPage: 1, hasMore: true, error: null);
    } else {
      if (!state.hasMore) return;
      state = state.copyWith(isMoreLoading: true);
    }

    try {
      final result = await _repository.fetchFeed(state.currentPage);
      final List<PostModel> newPosts = result['posts'];
      final int currentPage = result['current_page'];
      final int lastPage = result['last_page'];

      state = state.copyWith(
        posts: refresh ? newPosts : [...state.posts, ...newPosts],
        currentPage: currentPage + 1,
        hasMore: currentPage < lastPage,
        isLoading: false,
        isMoreLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isMoreLoading: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<bool> createPost(String content, File? image) async {
    try {
      final post = await _repository.createPost(content, image);
      state = state.copyWith(
        posts: [post, ...state.posts],
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deletePost(int postId) async {
    try {
      await _repository.deletePost(postId);
      state = state.copyWith(
        posts: state.posts.where((post) => post.id != postId).toList(),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> toggleLike(int postId) async {
    final currentUserId = _ref.read(authProvider).user?.id;
    if (currentUserId == null) return;

    // Optimistic Update
    final originalPosts = [...state.posts];
    final postIndex = state.posts.indexWhere((p) => p.id == postId);
    if (postIndex == -1) return;

    final post = state.posts[postIndex];
    final isLiked = post.isLikedBy(currentUserId);

    final updatedLikes = isLiked
        ? post.likes.where((l) => l.userId != currentUserId).toList()
        : [...post.likes, LikeModel(id: 0, userId: currentUserId, postId: postId)];

    final updatedPost = post.copyWith(
      likes: updatedLikes,
      likesCount: isLiked ? post.likesCount - 1 : post.likesCount + 1,
    );

    state.posts[postIndex] = updatedPost;
    state = state.copyWith(posts: [...state.posts]);

    try {
      final result = await _repository.toggleLike(postId);
      // Synchronize with server response
      final serverLiked = result['liked'];
      final serverCount = result['likes_count'];

      // Update state again if needed to ensure accurate ID mapping
      final freshPostIndex = state.posts.indexWhere((p) => p.id == postId);
      if (freshPostIndex != -1) {
        final currentPost = state.posts[freshPostIndex];
        // Fetch new likes array logic could go here or simply update count
        state.posts[freshPostIndex] = currentPost.copyWith(
          likesCount: serverCount,
        );
        state = state.copyWith(posts: [...state.posts]);
      }
    } catch (e) {
      // Revert on error
      state = state.copyWith(posts: originalPosts);
    }
  }

  void incrementCommentsCount(int postId) {
    final postIndex = state.posts.indexWhere((p) => p.id == postId);
    if (postIndex != -1) {
      final post = state.posts[postIndex];
      state.posts[postIndex] = post.copyWith(commentsCount: post.commentsCount + 1);
      state = state.copyWith(posts: [...state.posts]);
    }
  }
}
