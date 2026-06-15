<?php

namespace App\Repositories;

use App\Models\MarketplaceItem;
use App\Models\Category;

class MarketplaceRepository
{
    public function getCategories()
    {
        return Category::where('type', 'marketplace')->get();
    }

    public function paginateItems(int $perPage = 10, ?int $categoryId = null, ?int $userId = null)
    {
        $query = MarketplaceItem::with(['user', 'category']);

        if ($categoryId) {
            $query->where('category_id', $categoryId);
        }

        if ($userId) {
            $query->where('user_id', $userId);
        }

        return $query->orderBy('created_at', 'desc')->paginate($perPage);
    }

    public function find(int $id): ?MarketplaceItem
    {
        return MarketplaceItem::with(['user', 'category'])->find($id);
    }

    public function create(array $data): MarketplaceItem
    {
        return MarketplaceItem::create($data);
    }

    public function update(MarketplaceItem $item, array $data): bool
    {
        return $item->update($data);
    }

    public function delete(MarketplaceItem $item): bool
    {
        return $item->delete();
    }
}
