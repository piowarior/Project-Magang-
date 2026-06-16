Buatkan aplikasi mobile Android menggunakan Flutter dengan nama "CampusConnect".

CampusConnect adalah aplikasi sosial dan informasi khusus mahasiswa kampus yang menggabungkan fitur komunitas, informasi akademik, dan interaksi mahasiswa dalam satu platform.

Gunakan arsitektur client-server:

Frontend:

* Flutter (Material 3 UI modern)
* State management: Riverpod atau Provider
* Clean architecture sederhana (presentation, domain, data)

Backend:

* Laravel 12 REST API
* Authentication menggunakan Laravel Sanctum atau JWT

Database:

* MySQL / MariaDB

Fitur utama aplikasi:

1. Autentikasi & Profil Mahasiswa

* Registrasi akun mahasiswa
* Login & logout
* Profil (nama, NIM, jurusan, angkatan, foto profil)
* Edit profil

2. Feed Kampus (Social Feed)

* Posting teks + gambar
* Like postingan
* Komentar
* Hapus postingan sendiri
* Timeline berdasarkan semua user

3. Forum Diskusi

* Buat topik diskusi
* Balas thread
* Sistem kategori (Akademik, Organisasi, Teknologi, Umum)

4. Informasi Kampus

* Pengumuman dari admin
* Jadwal kegiatan kampus
* Event kampus
* Pinned announcement

5. Marketplace Mini (opsional tapi penting)

* Jual beli barang bekas mahasiswa (buku, laptop, dll)
* Posting barang + harga + foto
* Chat sederhana antara pembeli dan penjual

6. Chat System

* Chat antar user (real-time atau polling API)
* List percakapan

7. Notifikasi

* Like dan komentar
* Pengumuman kampus
* Chat masuk

8. Admin Panel API

* Kelola user
* Kelola postingan
* Kelola pengumuman
* Moderasi konten

Database minimal:

* users
* posts
* comments
* likes
* messages
* conversations
* announcements
* marketplace_items
* categories


