import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/forum_model.dart';
import '../repositories/forum_repository.dart';

class ForumState {
  final List<ForumCategoryModel> categories;
  final int? selectedCategoryId;
  final List<ForumTopicModel> topics;
  final int currentPage;
  final bool hasMore;
  final bool isLoading;
  final bool isMoreLoading;
  final String? error;

  ForumState({
    this.categories = const [],
    this.selectedCategoryId,
    this.topics = const [],
    this.currentPage = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.isMoreLoading = false,
    this.error,
  });

  ForumState copyWith({
    List<ForumCategoryModel>? categories,
    int? selectedCategoryId,
    List<ForumTopicModel>? topics,
    int? currentPage,
    bool? hasMore,
    bool? isLoading,
    bool? isMoreLoading,
    String? error,
  }) {
    return ForumState(
      categories: categories ?? this.categories,
      selectedCategoryId: selectedCategoryId, // allow null to deselect or show all
      topics: topics ?? this.topics,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isMoreLoading: isMoreLoading ?? this.isMoreLoading,
      error: error,
    );
  }
}

final forumProvider = StateNotifierProvider<ForumNotifier, ForumState>((ref) {
  final repository = ref.read(forumRepositoryProvider);
  return ForumNotifier(repository);
});

class ForumNotifier extends StateNotifier<ForumState> {
  final ForumRepository _repository;

  ForumNotifier(this._repository) : super(ForumState()) {
    initForum();
  }

  Future<void> initForum() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final categories = await _repository.fetchCategories();
      // Set the first category as default if available
      final defaultCatId = categories.isNotEmpty ? categories.first.id : null;
      
      state = state.copyWith(
        categories: categories,
        selectedCategoryId: defaultCatId,
        isLoading: false,
      );

      // Fetch topics for default category
      fetchTopics(refresh: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void selectCategory(int? categoryId) {
    if (state.selectedCategoryId == categoryId) return;
    state = ForumState(
      categories: state.categories,
      selectedCategoryId: categoryId,
      isLoading: true,
    );
    fetchTopics(refresh: true);
  }

  Future<void> fetchTopics({bool refresh = false}) async {
    if (state.isMoreLoading) return;

    if (refresh) {
      state = state.copyWith(isLoading: true, currentPage: 1, hasMore: true, error: null);
    } else {
      if (!state.hasMore) return;
      state = state.copyWith(isMoreLoading: true);
    }

    try {
      final result = await _repository.fetchTopics(state.currentPage, state.selectedCategoryId);
      final List<ForumTopicModel> newTopics = result['topics'];
      final int currentPage = result['current_page'];
      final int lastPage = result['last_page'];

      state = state.copyWith(
        topics: refresh ? newTopics : [...state.topics, ...newTopics],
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

  Future<bool> createTopic({required int categoryId, required String title, required String content}) async {
    try {
      final topic = await _repository.createTopic(
        categoryId: categoryId,
        title: title,
        content: content,
      );

      // If the created topic belongs to the currently active category, insert it at index 0
      if (state.selectedCategoryId == categoryId) {
        state = state.copyWith(
          topics: [topic, ...state.topics],
        );
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  void incrementTopicRepliesCount(int topicId) {
    final topicIndex = state.topics.indexWhere((t) => t.id == topicId);
    if (topicIndex != -1) {
      final topic = state.topics[topicIndex];
      state.topics[topicIndex] = topic.copyWith(repliesCount: topic.repliesCount + 1);
      state = state.copyWith(topics: [...state.topics]);
    }
  }
}
