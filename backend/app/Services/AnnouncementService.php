<?php

namespace App\Services;

use App\Repositories\AnnouncementRepository;
use App\Models\Announcement;
use App\Models\User;
use App\Models\Notification;

class AnnouncementService
{
    protected AnnouncementRepository $announcementRepository;

    public function __construct(AnnouncementRepository $announcementRepository)
    {
        $this->announcementRepository = $announcementRepository;
    }

    public function getAnnouncements()
    {
        return $this->announcementRepository->getAll();
    }

    public function createAnnouncement(int $adminId, array $data): Announcement
    {
        $data['user_id'] = $adminId;
        $announcement = $this->announcementRepository->create($data);

        // Notify all students in the system about the new announcement
        $students = User::where('role', 'student')->get();
        
        foreach ($students as $student) {
            Notification::create([
                'user_id' => $student->id,
                'type' => 'announcement',
                'data' => [
                    'announcement_id' => $announcement->id,
                    'title' => $announcement->title,
                    'message' => "Pengumuman baru: {$announcement->title}"
                ]
            ]);
        }

        return $announcement;
    }

    public function deleteAnnouncement(int $id): void
    {
        $announcement = $this->announcementRepository->find($id);

        if (!$announcement) {
            throw new \Exception('Pengumuman tidak ditemukan');
        }

        $this->announcementRepository->delete($announcement);
    }
}
