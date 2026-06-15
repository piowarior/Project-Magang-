<?php

namespace App\Repositories;

use App\Models\Post;
use App\Models\Like;
use App\Models\Comment;

class PostRepository
{
    public function paginateAll(int $perPage = 10)
    {
        return Post::with(['user', 'comments.user', 'likes'])
            ->withCount(['comments', 'likes'])
            ->orderBy('created_at', 'desc')
            ->paginate($perPage);
    }

    public function find(int $id): ?Post
    {
        return Post::find($id);
    }

    public function create(array $data): Post
    {
        return Post::create($data);
    }

    public function delete(Post $post): bool
    {
        return $post->delete();
    }

    public function toggleLike(Post $post, int $userId): array
    {
        $like = Like::where('post_id', $post->id)->where('user_id', $userId)->first();

        if ($like) {
            $like->delete();
            $liked = false;
        } else {
            Like::create([
                'post_id' => $post->id,
                'user_id' => $userId
            ]);
            $liked = true;
        }

        return [
            'liked' => $liked,
            'likes_count' => $post->likes()->count()
        ];
    }

    public function addComment(int $postId, int $userId, string $content): Comment
    {
        $comment = Comment::create([
            'post_id' => $postId,
            'user_id' => $userId,
            'content' => $content
        ]);

        return $comment->load('user');
    }

    public function getComments(int $postId)
    {
        return Comment::where('post_id', $postId)->with('user')->orderBy('created_at', 'asc')->get();
    }
}
