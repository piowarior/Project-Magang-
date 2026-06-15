<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\Category;
use App\Models\Post;
use App\Models\Comment;
use App\Models\Like;
use App\Models\ForumTopic;
use App\Models\ForumReply;
use App\Models\Announcement;
use App\Models\MarketplaceItem;
use App\Models\Conversation;
use App\Models\Message;
use Illuminate\Support\Str;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // 1. Seed Categories
        $forumCats = [
            ['name' => 'Akademik', 'slug' => 'akademik', 'type' => 'forum', 'description' => 'Diskusi seputar perkuliahan, tugas, dan dosen.'],
            ['name' => 'Organisasi', 'slug' => 'organisasi', 'type' => 'forum', 'description' => 'Info kegiatan BEM, HIMA, dan UKM.'],
            ['name' => 'Teknologi', 'slug' => 'teknologi', 'type' => 'forum', 'description' => 'Berbagi tren teknologi, coding, dan gadget.'],
            ['name' => 'Umum', 'slug' => 'umum', 'type' => 'forum', 'description' => 'Diskusi santai dan interaksi umum mahasiswa.'],
        ];

        $marketCats = [
            ['name' => 'Buku Kuliah', 'slug' => 'buku-kuliah', 'type' => 'marketplace', 'description' => 'Buku bekas, modul, dan catatan kuliah.'],
            ['name' => 'Elektronik & Gadget', 'slug' => 'elektronik-gadget', 'type' => 'marketplace', 'description' => 'Laptop, HP, charger, mouse, dll.'],
            ['name' => 'Perlengkapan Kos', 'slug' => 'perlengkapan-kos', 'type' => 'marketplace', 'description' => 'Kipas angin, dispenser, kasur, lemari.'],
            ['name' => 'Lain-lain', 'slug' => 'lain-lain', 'type' => 'marketplace', 'description' => 'Barang kebutuhan mahasiswa lainnya.'],
        ];

        foreach (array_merge($forumCats, $marketCats) as $cat) {
            Category::create($cat);
        }

        // 2. Seed Users
        $admin = User::create([
            'name' => 'Administrator CampusConnect',
            'email' => 'admin@campus.ac.id',
            'nim' => '00000000',
            'jurusan' => 'Biro Administrasi Akademik',
            'angkatan' => 2020,
            'role' => 'admin',
            'password' => bcrypt('password'),
        ]);

        $student1 = User::create([
            'name' => 'Budi Setiawan',
            'email' => 'budi@campus.ac.id',
            'nim' => '22010101',
            'jurusan' => 'Teknik Informatika',
            'angkatan' => 2022,
            'role' => 'student',
            'password' => bcrypt('password'),
        ]);

        $student2 = User::create([
            'name' => 'Ani Wijaya',
            'email' => 'ani@campus.ac.id',
            'nim' => '23010102',
            'jurusan' => 'Sistem Informasi',
            'angkatan' => 2023,
            'role' => 'student',
            'password' => bcrypt('password'),
        ]);

        // 3. Seed Social Posts
        $post1 = Post::create([
            'user_id' => $student1->id,
            'content' => 'Ada yang tahu link download software Matlab untuk tugas kalkulus lanjut? Terima kasih sebelumnya!',
        ]);

        $post2 = Post::create([
            'user_id' => $student2->id,
            'content' => 'Suasana perpustakaan sore ini tenang banget, cocok buat yang mau fokus belajar UTS.',
        ]);

        // 4. Seed Comments & Likes
        Comment::create([
            'user_id' => $student2->id,
            'post_id' => $post1->id,
            'content' => 'Coba cek di portal IT Support kampus bud, biasanya ada lisensi gratis untuk mahasiswa.',
        ]);

        Like::create([
            'user_id' => $student2->id,
            'post_id' => $post1->id,
        ]);

        Like::create([
            'user_id' => $student1->id,
            'post_id' => $post2->id,
        ]);

        // 5. Seed Forum Topics & Replies
        $catAkademik = Category::where('slug', 'akademik')->first();
        $catTekno = Category::where('slug', 'teknologi')->first();

        $topic1 = ForumTopic::create([
            'user_id' => $student1->id,
            'category_id' => $catAkademik->id,
            'title' => 'Tips Lulus Mata Kuliah Algoritma & Struktur Data',
            'content' => 'Halo teman-teman, saya sedang kesulitan memahami materi Graph dan Tree. Ada tips belajar atau rekomendasi channel YouTube yang mudah dipahami?',
        ]);

        ForumReply::create([
            'user_id' => $student2->id,
            'topic_id' => $topic1->id,
            'content' => 'Coba tonton channel "Abdul Bari" di YouTube, penjelasan beliau mengenai visualisasi algoritma sangat mendetail dan mudah diikuti.',
        ]);

        // 6. Seed Announcements
        Announcement::create([
            'user_id' => $admin->id,
            'title' => 'Pengumuman Libur Hari Raya & Ujian Akhir Semester',
            'content' => 'Diberitahukan kepada seluruh mahasiswa bahwa perkuliahan diliburkan mulai tanggal 20 hingga 25 Juni 2026. Jadwal UAS akan dimulai serentak pada tanggal 29 Juni 2026. Harap persiapkan diri dengan baik.',
            'is_pinned' => true,
            'type' => 'announcement',
        ]);

        Announcement::create([
            'user_id' => $admin->id,
            'title' => 'Seminar Teknologi: Pengenalan AI di Industri Modern',
            'content' => 'Ikuti seminar teknologi bertema Kecerdasan Buatan yang diselenggarakan oleh HIMA IF. Menghadirkan pembicara dari Tech Startup Nasional. Waktu: 22 Juni 2026 pukul 09.00 WIB di Aula Kampus Utama.',
            'is_pinned' => false,
            'type' => 'event',
            'event_date' => '2026-06-22 09:00:00',
        ]);

        // 7. Seed Marketplace Items
        $catBuku = Category::where('slug', 'buku-kuliah')->first();
        $catElek = Category::where('slug', 'elektronik-gadget')->first();

        MarketplaceItem::create([
            'user_id' => $student1->id,
            'category_id' => $catBuku->id,
            'title' => 'Buku Algoritma Pemrograman C++ Second',
            'description' => 'Kondisi 85% masih mulus, tidak ada coretan pulpen, hanya sedikit lipatan di cover belakang. Sangat berguna untuk maba TI.',
            'price' => 45000.00,
            'image_path' => null,
            'status' => 'available',
        ]);

        MarketplaceItem::create([
            'user_id' => $student2->id,
            'category_id' => $catElek->id,
            'title' => 'Keyboard Mechanical Rexis Max',
            'description' => 'Blue switch, lampu RGB normal, mulus terawat lengkap dengan box. Alasan jual karena sudah upgrade ke wireless.',
            'price' => 175000.00,
            'image_path' => null,
            'status' => 'available',
        ]);

        // 8. Seed Chat Conversation & Message
        $conversation = Conversation::create([
            'user_one_id' => $student1->id,
            'user_two_id' => $student2->id,
            'last_message_at' => now(),
        ]);

        Message::create([
            'conversation_id' => $conversation->id,
            'sender_id' => $student1->id,
            'message' => 'Halo Ani, saya tertarik dengan Keyboard Rexis yang kamu pasang di marketplace. Masih ada barangnya?',
        ]);

        Message::create([
            'conversation_id' => $conversation->id,
            'sender_id' => $student2->id,
            'message' => 'Halo Budi, iya masih ada kok. Keyboardnya bisa langsung dicoba besok siang di kantin teknik kalau mau.',
            'is_read' => false,
        ]);
    }
}
