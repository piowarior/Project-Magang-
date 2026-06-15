<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\MarketplaceService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Http\JsonResponse;

class MarketplaceController extends Controller
{
    protected MarketplaceService $marketplaceService;

    public function __construct(MarketplaceService $marketplaceService)
    {
        $this->marketplaceService = $marketplaceService;
    }

    public function categories(): JsonResponse
    {
        $categories = $this->marketplaceService->getCategories();
        return response()->json([
            'success' => true,
            'message' => 'Kategori marketplace berhasil diambil',
            'data' => $categories
        ]);
    }

    public function index(Request $request): JsonResponse
    {
        $perPage = $request->query('per_page', 10);
        $categoryId = $request->query('category_id');
        $userId = $request->query('user_id');

        $items = $this->marketplaceService->getItems($perPage, $categoryId, $userId);
        return response()->json([
            'success' => true,
            'message' => 'Daftar barang berhasil diambil',
            'data' => $items
        ]);
    }

    public function show(int $id): JsonResponse
    {
        try {
            $item = $this->marketplaceService->getItemDetails($id);
            return response()->json([
                'success' => true,
                'message' => 'Detail barang berhasil diambil',
                'data' => $item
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
            'description' => 'required|string',
            'price' => 'required|numeric|min:0',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,gif|max:5120',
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
            $item = $this->marketplaceService->createItem($request->user()->id, $request->all(), $image);
            return response()->json([
                'success' => true,
                'message' => 'Barang berhasil diiklankan',
                'data' => $item
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengiklankan barang: ' . $e->getMessage()
            ], 500);
        }
    }

    public function updateStatus(int $id, Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'status' => 'required|in:available,sold',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validasi gagal',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $item = $this->marketplaceService->updateStatus($request->user()->id, $id, $request->status);
            return response()->json([
                'success' => true,
                'message' => 'Status barang berhasil diperbarui',
                'data' => $item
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

    public function destroy(int $id, Request $request): JsonResponse
    {
        try {
            $this->marketplaceService->deleteItem($request->user()->id, $id);
            return response()->json([
                'success' => true,
                'message' => 'Barang berhasil dihapus'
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
}
