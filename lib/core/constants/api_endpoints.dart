import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiEndpoints {
  // Dynamically resolve baseUrl based on Platform for easy testing
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000/api';
    }
    return Platform.isAndroid ? 'http://10.0.2.2:8000/api' : 'http://localhost:8000/api';
  }

  static String get storageUrl {
    if (kIsWeb) {
      return 'http://localhost:8000';
    }
    return Platform.isAndroid ? 'http://10.0.2.2:8000' : 'http://localhost:8000';
  }

  // Auth Endpoints
  static const String register = '/register';
  static const String login = '/login';
  static const String logout = '/logout';
  static const String profile = '/profile';
  static const String updateProfile = '/profile/update';

  // Feed (Posts) Endpoints
  static const String posts = '/posts';
  static String likePost(int id) => '/posts/$id/like';
  static String comments(int id) => '/posts/$id/comments';

  // Forum Endpoints
  static const String categories = '/categories';
  static const String forum = '/forum';
  static String forumDetail(int id) => '/forum/$id';
  static String forumReplies(int id) => '/forum/$id/replies';

  // Announcements
  static const String announcements = '/announcements';

  // Marketplace Endpoints
  static const String marketplaceCategories = '/marketplace/categories';
  static const String marketplace = '/marketplace';
  static String marketplaceDetail(int id) => '/marketplace/$id';
  static String marketplaceStatus(int id) => '/marketplace/$id/status';

  // Chat Endpoints
  static const String conversations = '/conversations';
  static const String sendMessage = '/conversations/messages';
  static const String startConversation = '/conversations/start';
  static String messages(int id) => '/conversations/$id/messages';

  // Notifications Endpoints
  static const String notifications = '/notifications';
  static const String readNotifications = '/notifications/read';

  // Admin Endpoints
  static const String adminStats = '/admin/stats';
  static const String adminUsers = '/admin/users';
  static String adminDeleteUser(int id) => '/admin/users/$id';
  static const String adminAnnouncements = '/admin/announcements';
  static String adminDeleteAnnouncement(int id) => '/admin/announcements/$id';
}
