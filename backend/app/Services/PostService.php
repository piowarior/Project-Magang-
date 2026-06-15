<?php

namespace App\Services;

use App\Repositories\PostRepository;
use App\Models\Post;
use App\Models\Comment;
use App\Models\Notification;
use App\Models\User;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\UnauthorizedException;

class PostService
{
    protected PostRepository $postRepository;

    public function __construct(PostRepository $postRepository)
    {
        $this->postRepository = $postRepository;
    }

    public function getFeed(int $perPage = 10)
    {
        return $this->postRepository->paginateAll($perPage);
    }

    public function createPost(int $userId, string $content, $image = null): Post
    {
        $data = [
            'user_id' => $userId,
            'content' => $content,
        ];

        if ($image) {
            $path = $image->store('posts', 'public');
            $data['image_path'] = '/storage/' . $path;
        }

        return $this->postRepository->create($data)->load('user');
    }

    public function deletePost(int $userId, int $postId): void
    {
        $post = $this->postRepository->find($postId);

        if (!$post) {
            throw new \Exception('Postingan tidak ditemukan');
        }

        // Only allow post creator or admin to delete
        if ($post->user_id !== $userId) {
            $user = User::find($userId);
            if (!$user || $user->role !== 'admin') {
                throw new UnauthorizedException('Anda tidak memiliki akses untuk menghapus postingan ini');
            }
        }

        // Delete image if exists
        if ($post->image_path) {
            $path = str_replace('/storage/', '', $post->image_path);
            Storage::disk('public')->delete($path);
        }

        $this->postRepository->delete($post);
    }

    public function toggleLike(User $user, int $postId): array
    {
        $post = $this->postRepository->find($postId);

        if (!$post) {
            throw new \Exception('Postingan tidak ditemukan');
        }

        $result = $this->postRepository->toggleLike($post, $user->id);

        // Send notification if liked and not self-liking
        if ($result['liked'] && $post->user_id !== $user->id) {
            Notification::create([
                'user_id' => $post->user_id,
                'type' => 'like',
                'data' => [
                    'user_id' => $user->id,
                    'user_name' => $user->name,
                    'post_id' => $post->id,
                    'message' => "{$user->name} menyukai postingan Anda."
                ]
            ]);
        }

        return $result;
    }

    public function addComment(User $user, int $postId, string $content): Comment
    {
        $post = $this->postRepository->find($postId);

        if (!$post) {
            throw new \Exception('Postingan tidak ditemukan');
        }

        $comment = $this->postRepository->addComment($postId, $user->id, $content);

        // Send notification if not self-commenting
        if ($post->user_id !== $user->id) {
            Notification::create([
                'user_id' => $post->user_id,
                'type' => 'comment',
                'data' => [
                    'user_id' => $user->id,
                    'user_name' => $user->name,
                    'post_id' => $post->id,
                    'comment_id' => $comment->id,
                    'message' => "{$user->name} berkomentar pada postingan Anda: \"{$content}\""
                ]
            ]);
        }

        return $comment;
    }

    public function getComments(int $postId)
    {
        return $this->postRepository->getComments($postId);
    }
}
