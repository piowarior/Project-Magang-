<?php

namespace App\Repositories;

use App\Models\Announcement;

class AnnouncementRepository
{
    public function getAll()
    {
        return Announcement::with('user')
            ->orderBy('is_pinned', 'desc')
            ->orderBy('created_at', 'desc')
            ->get();
    }

    public function find(int $id): ?Announcement
    {
        return Announcement::find($id);
    }

    public function create(array $data): Announcement
    {
        return Announcement::create($data);
    }

    public function update(Announcement $announcement, array $data): bool
    {
        return $announcement->update($data);
    }

    public function delete(Announcement $announcement): bool
    {
        return $announcement->delete();
    }
}
