<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\ForumService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Http\JsonResponse;

class ForumController extends Controller
{
    protected ForumService $forumService;

    public function __construct(ForumService $forumService)
    {
        $this->forumService = $forumService;
    }

    public function categories(): JsonResponse
    {
        $categories = $this->forumService->getCategories();
        return response()->json([
            'success' => true,
            'message' => 'Kategori berhasil diambil',
            'data' => $categories
        ]);
    }

    public function index(Request $request): JsonResponse
    {
        $perPage = $request->query('per_page', 10);
        $categoryId = $request->query('category_id');

        $topics = $this->forumService->getTopics($perPage, $categoryId);
        return response()->json([
            'success' => true,
            'message' => 'Topik diskusi berhasil diambil',
            'data' => $topics
        ]);
    }

    public function show(int $id): JsonResponse
    {
        try {
            $topic = $this->forumService->getTopicDetails($id);
            return response()->json([
                'success' => true,
                'message' => 'Detail topik diskusi berhasil diambil',
                'data' => $topic
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 404);
        }
    }

    public function store(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'category_id' => 'required|exists:categories,id',
            'title' => 'required|string|max:255',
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
            $topic = $this->forumService->createTopic($request->user()->id, $request->all());
            return response()->json([
                'success' => true,
                'message' => 'Topik diskusi berhasil dibuat',
                'data' => $topic
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal membuat topik: ' . $e->getMessage()
            ], 500);
        }
    }

    public function storeReply(int $id, Request $request): JsonResponse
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
            $reply = $this->forumService->createReply($request->user(), $id, $request->content);
            return response()->json([
                'success' => true,
                'message' => 'Balasan berhasil ditambahkan',
                'data' => $reply
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 404);
        }
    }
}
