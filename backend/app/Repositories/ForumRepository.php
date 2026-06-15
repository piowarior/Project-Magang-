<?php

namespace App\Repositories;

use App\Models\Category;
use App\Models\ForumTopic;
use App\Models\ForumReply;

class ForumRepository
{
    public function getCategories(string $type = 'forum')
    {
        return Category::where('type', $type)->get();
    }

    public function paginateTopics(int $perPage = 10, ?int $categoryId = null)
    {
        $query = ForumTopic::with(['user', 'category'])
            ->withCount('replies');

        if ($categoryId) {
            $query->where('category_id', $categoryId);
        }

        return $query->orderBy('created_at', 'desc')->paginate($perPage);
    }

    public function findTopicWithReplies(int $id): ?ForumTopic
    {
        return ForumTopic::with(['user', 'category', 'replies.user'])
            ->withCount('replies')
            ->find($id);
    }

    public function findTopic(int $id): ?ForumTopic
    {
        return ForumTopic::find($id);
    }

    public function createTopic(array $data): ForumTopic
    {
        return ForumTopic::create($data);
    }

    public function createReply(array $data): ForumReply
    {
        return ForumReply::create($data);
    }
}
