<?php

namespace App\Services;

use App\Repositories\ForumRepository;
use App\Models\ForumTopic;
use App\Models\ForumReply;
use App\Models\Notification;
use App\Models\User;

class ForumService
{
    protected ForumRepository $forumRepository;

    public function __construct(ForumRepository $forumRepository)
    {
        $this->forumRepository = $forumRepository;
    }

    public function getCategories()
    {
        return $this->forumRepository->getCategories('forum');
    }

    public function getTopics(int $perPage = 10, ?int $categoryId = null)
    {
        return $this->forumRepository->paginateTopics($perPage, $categoryId);
    }

    public function getTopicDetails(int $id): ForumTopic
    {
        $topic = $this->forumRepository->findTopicWithReplies($id);

        if (!$topic) {
            throw new \Exception('Topik diskusi tidak ditemukan');
        }

        return $topic;
    }

    public function createTopic(int $userId, array $data): ForumTopic
    {
        $data['user_id'] = $userId;
        return $this->forumRepository->createTopic($data)->load(['user', 'category']);
    }

    public function createReply(User $user, int $topicId, string $content): ForumReply
    {
        $topic = $this->forumRepository->findTopic($topicId);

        if (!$topic) {
            throw new \Exception('Topik diskusi tidak ditemukan');
        }

        $reply = $this->forumRepository->createReply([
            'user_id' => $user->id,
            'topic_id' => $topicId,
            'content' => $content
        ]);

        // Send notification to topic author if not replying to self
        if ($topic->user_id !== $user->id) {
            Notification::create([
                'user_id' => $topic->user_id,
                'type' => 'forum_reply',
                'data' => [
                    'user_id' => $user->id,
                    'user_name' => $user->name,
                    'topic_id' => $topic->id,
                    'topic_title' => $topic->title,
                    'message' => "{$user->name} membalas diskusi Anda: \"{$topic->title}\""
                ]
            ]);
        }

        return $reply->load('user');
    }
}
