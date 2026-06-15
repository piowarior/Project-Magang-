<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PostController;
use App\Http\Controllers\Api\ForumController;
use App\Http\Controllers\Api\MarketplaceController;
use App\Http\Controllers\Api\ChatController;
use App\Http\Controllers\Api\AnnouncementController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\AdminController;

// Public Routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Authenticated Routes (Requires Sanctum Token)
Route::middleware('auth:sanctum')->group(function () {
    // Auth Profile
    Route::get('/profile', [AuthController::class, 'profile']);
    Route::post('/profile/update', [AuthController::class, 'update']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // Social Feed (Posts)
    Route::get('/posts', [PostController::class, 'index']);
    Route::post('/posts', [PostController::class, 'store']);
    Route::delete('/posts/{id}', [PostController::class, 'destroy']);
    Route::post('/posts/{id}/like', [PostController::class, 'toggleLike']);
    Route::get('/posts/{id}/comments', [PostController::class, 'commentsIndex']);
    Route::post('/posts/{id}/comments', [PostController::class, 'commentsStore']);

    // Forum Diskusi
    Route::get('/categories', [ForumController::class, 'categories']);
    Route::get('/forum', [ForumController::class, 'index']);
    Route::get('/forum/{id}', [ForumController::class, 'show']);
    Route::post('/forum', [ForumController::class, 'store']);
    Route::post('/forum/{id}/replies', [ForumController::class, 'storeReply']);

    // Announcements & Campus Events
    Route::get('/announcements', [AnnouncementController::class, 'index']);

    // Marketplace Mini
    Route::get('/marketplace/categories', [MarketplaceController::class, 'categories']);
    Route::get('/marketplace', [MarketplaceController::class, 'index']);
    Route::post('/marketplace', [MarketplaceController::class, 'store']);
    Route::get('/marketplace/{id}', [MarketplaceController::class, 'show']);
    Route::put('/marketplace/{id}/status', [MarketplaceController::class, 'updateStatus']);
    Route::delete('/marketplace/{id}', [MarketplaceController::class, 'destroy']);

    // Chat System
    Route::get('/conversations', [ChatController::class, 'index']);
    Route::get('/conversations/{id}/messages', [ChatController::class, 'messages']);
    Route::post('/conversations/messages', [ChatController::class, 'send']);
    Route::post('/conversations/start', [ChatController::class, 'start']);

    // Notifications
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::post('/notifications/read', [NotificationController::class, 'markAllAsRead']);

    // Admin Panel Actions
    Route::get('/admin/stats', [AdminController::class, 'dashboardStats']);
    Route::get('/admin/users', [AdminController::class, 'indexUsers']);
    Route::delete('/admin/users/{id}', [AdminController::class, 'destroyUser']);
    Route::post('/admin/announcements', [AnnouncementController::class, 'store']);
    Route::delete('/admin/announcements/{id}', [AnnouncementController::class, 'destroy']);
});
