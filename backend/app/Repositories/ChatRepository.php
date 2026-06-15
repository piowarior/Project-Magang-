<?php

namespace App\Repositories;

use App\Models\Conversation;
use App\Models\Message;
use App\Models\User;

class ChatRepository
{
    public function getUserConversations(int $userId)
    {
        return Conversation::where('user_one_id', $userId)
            ->orWhere('user_two_id', $userId)
            ->with(['userOne', 'userTwo', 'messages' => function ($query) {
                $query->orderBy('created_at', 'desc')->limit(1);
            }])
            ->orderBy('last_message_at', 'desc')
            ->get();
    }

    public function findConversationById(int $id): ?Conversation
    {
        return Conversation::find($id);
    }

    public function findConversationBetweenUsers(int $userOneId, int $userTwoId): ?Conversation
    {
        return Conversation::where(function ($query) use ($userOneId, $userTwoId) {
            $query->where('user_one_id', $userOneId)->where('user_two_id', $userTwoId);
        })->orWhere(function ($query) use ($userOneId, $userTwoId) {
            $query->where('user_one_id', $userTwoId)->where('user_two_id', $userOneId);
        })->first();
    }

    public function createConversation(int $userOneId, int $userTwoId): Conversation
    {
        // Sort user IDs to respect the unique index: user_one_id < user_two_id
        $firstId = min($userOneId, $userTwoId);
        $secondId = max($userOneId, $userTwoId);

        return Conversation::create([
            'user_one_id' => $firstId,
            'user_two_id' => $secondId,
            'last_message_at' => now()
        ]);
    }

    public function getConversationMessages(int $conversationId)
    {
        return Message::where('conversation_id', $conversationId)
            ->with('sender')
            ->orderBy('created_at', 'asc')
            ->get();
    }

    public function createMessage(array $data): Message
    {
        return Message::create($data);
    }

    public function markMessagesAsRead(int $conversationId, int $recipientId): void
    {
        Message::where('conversation_id', $conversationId)
            ->where('sender_id', '!=', $recipientId)
            ->where('is_read', false)
            ->update(['is_read' => true]);
    }
}
