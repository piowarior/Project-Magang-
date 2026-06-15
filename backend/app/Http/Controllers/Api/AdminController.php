<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Post;
use App\Models\ForumTopic;
use App\Models\MarketplaceItem;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class AdminController extends Controller
{
    private function checkAdmin(Request $request)
    {
        if ($request->user()->role !== 'admin') {
            throw new \Illuminate\Validation\UnauthorizedException('Akses ditolak. Hanya admin yang memiliki otoritas.');
        }
    }

    public function dashboardStats(Request $request): JsonResponse
    {
        try {
            $this->checkAdmin($request);

            return response()->json([
                'success' => true,
                'message' => 'Statistik admin berhasil diambil',
                'data' => [
                    'total_users' => User::count(),
                    'total_posts' => Post::count(),
                    'total_forum_topics' => ForumTopic::count(),
                    'total_marketplace_items' => MarketplaceItem::count(),
                ]
            ]);
        } catch (\Illuminate\Validation\UnauthorizedException $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 403);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 500);
        }
    }

    public function indexUsers(Request $request): JsonResponse
    {
        try {
            $this->checkAdmin($request);

            $users = User::orderBy('name', 'asc')->get();

            return response()->json([
                'success' => true,
                'message' => 'Daftar user berhasil diambil',
                'data' => $users
            ]);
        } catch (\Illuminate\Validation\UnauthorizedException $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 403);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 500);
        }
    }

    public function destroyUser(int $id, Request $request): JsonResponse
    {
        try {
            $this->checkAdmin($request);

            $user = User::find($id);

            if (!$user) {
                return response()->json([
                    'success' => false,
                    'message' => 'User tidak ditemukan'
                ], 404);
            }

            if ($user->role === 'admin') {
                return response()->json([
                    'success' => false,
                    'message' => 'Tidak dapat menghapus sesama admin'
                ], 400);
            }

            $user->delete();

            return response()->json([
                'success' => true,
                'message' => 'User berhasil dihapus'
            ]);
        } catch (\Illuminate\Validation\UnauthorizedException $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 403);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 500);
        }
    }
}
