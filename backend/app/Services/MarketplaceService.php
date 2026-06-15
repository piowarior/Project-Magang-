<?php

namespace App\Services;

use App\Repositories\MarketplaceRepository;
use App\Models\MarketplaceItem;
use App\Models\User;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\UnauthorizedException;

class MarketplaceService
{
    protected MarketplaceRepository $marketplaceRepository;

    public function __construct(MarketplaceRepository $marketplaceRepository)
    {
        $this->marketplaceRepository = $marketplaceRepository;
    }

    public function getCategories()
    {
        return $this->marketplaceRepository->getCategories();
    }

    public function getItems(int $perPage = 10, ?int $categoryId = null, ?int $userId = null)
    {
        return $this->marketplaceRepository->paginateItems($perPage, $categoryId, $userId);
    }

    public function getItemDetails(int $id): MarketplaceItem
    {
        $item = $this->marketplaceRepository->find($id);

        if (!$item) {
            throw new \Exception('Barang tidak ditemukan');
        }

        return $item;
    }

    public function createItem(int $userId, array $data, $image = null): MarketplaceItem
    {
        $data['user_id'] = $userId;
        $data['status'] = 'available';

        if ($image) {
            $path = $image->store('marketplace', 'public');
            $data['image_path'] = '/storage/' . $path;
        }

        return $this->marketplaceRepository->create($data)->load(['user', 'category']);
    }

    public function updateStatus(int $userId, int $itemId, string $status): MarketplaceItem
    {
        $item = $this->marketplaceRepository->find($itemId);

        if (!$item) {
            throw new \Exception('Barang tidak ditemukan');
        }

        if ($item->user_id !== $userId) {
            throw new UnauthorizedException('Anda tidak memiliki akses untuk memperbarui barang ini');
        }

        $this->marketplaceRepository->update($item, ['status' => $status]);

        return $item->fresh();
    }

    public function deleteItem(int $userId, int $itemId): void
    {
        $item = $this->marketplaceRepository->find($itemId);

        if (!$item) {
            throw new \Exception('Barang tidak ditemukan');
        }

        // Owner or Admin can delete
        if ($item->user_id !== $userId) {
            $user = User::find($userId);
            if (!$user || $user->role !== 'admin') {
                throw new UnauthorizedException('Anda tidak memiliki akses untuk menghapus barang ini');
            }
        }

        // Delete photo from storage if exists
        if ($item->image_path) {
            $path = str_replace('/storage/', '', $item->image_path);
            Storage::disk('public')->delete($path);
        }

        $this->marketplaceRepository->delete($item);
    }
}
