<?php

namespace App\Services;

use App\Repositories\ChatRepository;
use App\Models\Conversation;
use App\Models\Message;
use App\Models\Notification;
use App\Models\User;

class ChatService
{
    protected ChatRepository $chatRepository;

    public function __construct(ChatRepository $chatRepository)
    {
        $this->chatRepository = $chatRepository;
    }

    public function getConversations(int $userId)
    {
        $conversations = $this->chatRepository->getUserConversations($userId);

        // Map conversations to return the details of the OTHER user directly
        return $conversations->map(function ($convo) use ($userId) {
            $otherUser = $convo->user_one_id === $userId ? $convo->userTwo : $convo->userOne;
            $lastMessage = $convo->messages->first();

            return [
                'id' => $convo->id,
                'other_user' => $otherUser,
                'last_message' => $lastMessage ? $lastMessage->message : null,
                'last_message_sender_id' => $lastMessage ? $lastMessage->sender_id : null,
                'last_message_is_read' => $lastMessage ? $lastMessage->is_read : true,
                'last_message_at' => $convo->last_message_at,
            ];
        });
    }

    public function getMessages(int $userId, int $conversationId)
    {
        $convo = $this->chatRepository->findConversationById($conversationId);

        if (!$convo || ($convo->user_one_id !== $userId && $convo->user_two_id !== $userId)) {
            throw new \Exception('Percakapan tidak ditemukan atau akses ditolak');
        }

        // Mark incoming messages as read
        $this->chatRepository->markMessagesAsRead($conversationId, $userId);

        return $this->chatRepository->getConversationMessages($conversationId);
    }

    public function sendMessage(int $senderId, int $recipientId, string $text): Message
    {
        if ($senderId === $recipientId) {
            throw new \Exception('Tidak bisa mengirim pesan ke diri sendiri');
        }

        // 1. Find or create conversation
        $convo = $this->chatRepository->findConversationBetweenUsers($senderId, $recipientId);
        if (!$convo) {
            $convo = $this->chatRepository->createConversation($senderId, $recipientId);
        }

        // 2. Create message
        $message = $this->chatRepository->createMessage([
            'conversation_id' => $convo->id,
            'sender_id' => $senderId,
            'message' => $text,
            'is_read' => false
        ]);

        // 3. Update conversation last message time
        $convo->update(['last_message_at' => now()]);

        // 4. Send notification to recipient
        $sender = User::find($senderId);
        Notification::create([
            'user_id' => $recipientId,
            'type' => 'chat',
            'data' => [
                'conversation_id' => $convo->id,
                'sender_id' => $senderId,
                'sender_name' => $sender ? $sender->name : 'Seseorang',
                'message' => $text
            ]
        ]);

        return $message->load('sender');
    }

    public function getOrStartConversation(int $senderId, int $recipientId): array
    {
        $convo = $this->chatRepository->findConversationBetweenUsers($senderId, $recipientId);
        if (!$convo) {
            $convo = $this->chatRepository->createConversation($senderId, $recipientId);
        }

        $otherUser = User::find($recipientId);

        return [
            'id' => $convo->id,
            'other_user' => $otherUser,
            'last_message_at' => $convo->last_message_at
        ];
    }
}
