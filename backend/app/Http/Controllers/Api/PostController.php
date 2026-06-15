<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\PostService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Http\JsonResponse;

class PostController extends Controller
{
    protected PostService $postService;

    public function __construct(PostService $postService)
    {
        $this->postService = $postService;
    }

    public function index(Request $request): JsonResponse
    {
        $perPage = $request->query('per_page', 10);
        $feed = $this->postService->getFeed($perPage);

        return response()->json([
            'success' => true,
            'message' => 'Feed berhasil diambil',
            'data' => $feed
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'content' => 'required|string',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,gif|max:5120', // Max 5MB
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validasi gagal',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $image = $request->file('image');
            $post = $this->postService->createPost($request->user()->id, $request->content, $image);

            return response()->json([
                'success' => true,
                'message' => 'Postingan berhasil dibuat',
                'data' => $post
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal membuat postingan: ' . $e->getMessage()
            ], 500);
        }
    }

    public function destroy(int $id, Request $request): JsonResponse
    {
        try {
            $this->postService->deletePost($request->user()->id, $id);
            return response()->json([
                'success' => true,
                'message' => 'Postingan berhasil dihapus'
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
            ], 404);
        }
    }

    public function toggleLike(int $id, Request $request): JsonResponse
    {
        try {
            $result = $this->postService->toggleLike($request->user(), $id);
            return response()->json([
                'success' => true,
                'message' => $result['liked'] ? 'Postingan disukai' : 'Suka dibatalkan',
                'data' => $result
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 404);
        }
    }

    public function commentsIndex(int $id): JsonResponse
    {
        try {
            $comments = $this->postService->getComments($id);
            return response()->json([
                'success' => true,
                'message' => 'Komentar berhasil diambil',
                'data' => $comments
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 404);
        }
    }

    public function commentsStore(int $id, Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'content' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validasi gagal',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $comment = $this->postService->addComment($request->user(), $id, $request->content);
            return response()->json([
                'success' => true,
                'message' => 'Komentar berhasil ditambahkan',
                'data' => $comment
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 404);
        }
    }
}
