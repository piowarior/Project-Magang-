<?php

namespace App\Repositories;

use App\Models\User;

class UserRepository
{
    public function findByEmail(string $email): ?User
    {
        return User::where('email', $email)->first();
    }

    public function findById(int $id): ?User
    {
        return User::find($id);
    }

    public function findByNim(string $nim): ?User
    {
        return User::where('nim', $nim)->first();
    }

    public function create(array $data): User
    {
        return User::create($data);
    }

    public function update(User $user, array $data): bool
    {
        return $user->update($data);
    }

    public function getAllUsers()
    {
        return User::orderBy('id', 'desc')->get();
    }

    public function delete(User $user): bool
    {
        return $user->delete();
    }
}
