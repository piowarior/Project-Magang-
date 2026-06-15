# Dokumen Desain Sistem & Spesifikasi: CampusConnect

CampusConnect adalah aplikasi sosial dan informasi khusus mahasiswa kampus yang menggabungkan fitur komunitas, informasi akademik, dan interaksi mahasiswa dalam satu platform terpadu.

---

## 1. Konsep Lengkap Aplikasi

CampusConnect dirancang untuk mengatasi masalah fragmentasi informasi di lingkungan kampus. Biasanya, mahasiswa menggunakan banyak aplikasi berbeda (seperti WhatsApp/Telegram untuk chat, Instagram untuk info event, dan web portal akademik yang terpisah). 

CampusConnect menyatukan semuanya ke dalam satu platform mobile yang aman:
- **Sosial & Komunitas (Social Feed & Forum)**: Sarana interaksi informal dan akademik antar-mahasiswa.
- **Informasi Terpercaya (Announcements & Events)**: Sumber pengumuman resmi terpusat dari pihak kampus/admin.
- **Ekonomi Sirkular (Marketplace)**: Membantu mahasiswa menjual buku kuliah bekas atau peralatan kos kepada mahasiswa baru dengan aman.
- **Interaksi Langsung (Chat)**: Memfasilitasi komunikasi tanpa harus membagikan nomor telepon pribadi, menjaga privasi mahasiswa.

---

## 2. Use Case Diagram

Berikut adalah Use Case Diagram menggunakan sintaks Mermaid untuk menggambarkan interaksi aktor (Mahasiswa & Admin) dengan sistem.

```mermaid
left-to-right-direction
actor Mahasiswa
actor Admin

rectangle CampusConnect {
    Mahasiswa --> (Registrasi & Login)
    Mahasiswa --> (Kelola Profil)
    Mahasiswa --> (Melihat Linimasa Feed)
    Mahasiswa --> (Membuat & Menyukai Postingan)
    Mahasiswa --> (Mengomentari Postingan)
    Mahasiswa --> (Membuat Topik & Balas Forum)
    Mahasiswa --> (Mencari & Menjual Barang Marketplace)
    Mahasiswa --> (Mengirim Chat ke Penjual/User lain)
    Mahasiswa --> (Menerima Notifikasi)
    
    Admin --> (Moderasi Konten & Hapus Post)
    Admin --> (Mengelola Pengumuman Pinned & Normal)
    Admin --> (Mengelola Jadwal Kegiatan & Event)
    Admin --> (Mengelola Akun Mahasiswa)
}
```

---

## 3. Entity Relationship Diagram (ERD)

Database menggunakan MySQL / MariaDB dengan relasi antar-entitas sebagai berikut:

```mermaid
erDiagram
    users ||--o{ posts : "membuat"
    users ||--o{ comments : "menulis"
    users ||--o{ likes : "menyukai"
    users ||--o{ forum_topics : "membuat"
    users ||--o{ forum_replies : "membalas"
    users ||--o{ marketplace_items : "menjual"
    users ||--o{ messages : "mengirim"
    users ||--o{ notifications : "menerima"
    
    categories ||--o{ forum_topics : "kategori"
    categories ||--o{ marketplace_items : "kategori"
    
    posts ||--o{ comments : "memiliki"
    posts ||--o{ likes : "memiliki"
    
    forum_topics ||--o{ forum_replies : "memiliki"
    
    conversations ||--o{ messages : "memiliki"
    users ||--o{ conversations : "terlibat"
```

### Penjelasan Detail Tabel Database
1. **users**: Menyimpan data akun mahasiswa (nama, email, password, NIM, jurusan, angkatan, foto profil, dan status admin).
2. **posts**: Menyimpan postingan linimasa (teks + opsional gambar) dari mahasiswa.
3. **comments**: Komentar pada postingan linimasa.
4. **likes**: Menyimpan status "Suka" (Like) pada postingan untuk mencegah double-like.
5. **categories**: Menyimpan kategori untuk forum diskusi dan marketplace (misal: Akademik, Organisasi, Teknologi, Umum, Buku, Gadget, Kos).
6. **forum_topics**: Topik diskusi di forum.
7. **forum_replies**: Balasan thread diskusi di forum.
8. **announcements**: Pengumuman kampus dari admin (judul, isi, status *pinned*, tanggal event).
9. **marketplace_items**: Barang bekas yang dijual mahasiswa (nama barang, harga, deskripsi, foto, status ketersediaan).
10. **conversations**: Menghubungkan dua user yang sedang melakukan percakapan chat.
11. **messages**: Isi pesan chat di dalam percakapan.
12. **notifications**: Menyimpan riwayat notifikasi (tipe like, komentar, chat baru, pengumuman baru) untuk ditampilkan di aplikasi.

---

## 4. Struktur Backend Laravel

Backend menggunakan **Laravel 12** dengan arsitektur **Controller - Service - Repository (CSR)** untuk menjaga kode tetap modular, testable, dan bersih.

```
backend/
├── app/
│   ├── Http/
│   │   ├── Controllers/
│   │   │   ├── Api/
│   │   │   │   ├── AuthController.php
│   │   │   │   ├── PostController.php
│   │   │   │   ├── ForumController.php
│   │   │   │   ├── MarketplaceController.php
│   │   │   │   ├── ChatController.php
│   │   │   │   ├── AnnouncementController.php
│   │   │   │   └── AdminController.php
│   ├── Models/
│   │   ├── User.php
│   │   ├── Post.php
│   │   ├── Comment.php
│   │   ├── Like.php
│   │   ├── Category.php
│   │   ├── ForumTopic.php
│   │   ├── ForumReply.php
│   │   ├── Announcement.php
│   │   ├── MarketplaceItem.php
│   │   ├── Conversation.php
│   │   ├── Message.php
│   │   └── Notification.php
│   ├── Repositories/
│   │   ├── UserRepository.php
│   │   ├── PostRepository.php
│   │   ├── ForumRepository.php
│   │   ├── MarketplaceRepository.php
│   │   ├── ChatRepository.php
│   │   └── AnnouncementRepository.php
│   ├── Services/
│   │   ├── AuthService.php
│   │   ├── PostService.php
│   │   ├── ForumService.php
│   │   ├── MarketplaceService.php
│   │   ├── ChatService.php
│   │   └── AnnouncementService.php
```

---

## 5. Struktur Frontend Flutter

Frontend menggunakan **Flutter** dengan struktur **Clean Architecture sederhana** yang memisahkan antara UI (Presentation), Logika Bisnis & Model (Domain), dan Data Source (Data). State management yang digunakan adalah **Riverpod**.

```
lib/
├── core/
│   ├── constants/
│   │   ├── colors.dart         # Skema warna Material 3
│   │   └── api_endpoints.dart  # Daftar URL API
│   ├── theme/
│   │   └── app_theme.dart      # Konfigurasi Light/Dark theme
│   ├── network/
│   │   ├── dio_client.dart     # Custom HTTP Client
│   │   └── auth_interceptor.dart # Interseptor Bearer Token
│   └── widgets/
│       ├── custom_button.dart
│       ├── custom_text_field.dart
│       └── loading_error_widgets.dart
├── features/
│   ├── auth/
│   │   ├── data/               # AuthRepository & RemoteDataSource
│   │   ├── domain/             # UserModel
│   │   └── presentation/       # LoginScreen, RegisterScreen, ProfileScreen
│   ├── feed/
│   │   ├── data/               # FeedRepository
│   │   ├── domain/             # PostModel, CommentModel
│   │   └── presentation/       # FeedScreen, CommentScreen, CreatePostScreen
│   ├── forum/
│   │   ├── data/               # ForumRepository
│   │   ├── domain/             # ForumTopicModel, CategoryModel
│   │   └── presentation/       # ForumScreen, ForumDetailScreen, CreateTopicScreen
│   ├── marketplace/
│   │   ├── data/               # MarketplaceRepository
│   │   ├── domain/             # MarketplaceItemModel
│   │   └── presentation/       # MarketplaceScreen, ItemDetailScreen, AddItemScreen
│   ├── chat/
│   │   ├── data/               # ChatRepository
│   │   ├── domain/             # ConversationModel, MessageModel
│   │   └── presentation/       # ConversationListScreen, ChatScreen
│   └── info/
│       ├── data/               # InfoRepository
│       ├── domain/             # AnnouncementModel
│       └── presentation/       # InfoScreen, AnnouncementDetailScreen
└── main.dart                   # Entrypoint & Router
```

---

## 6. Daftar Endpoint REST API

Semua endpoint API mengembalikan data berformat JSON dengan standar respon:
`{ "success": true/false, "message": "...", "data": ... }`

| Kategori | Method | Endpoint | Keterangan | Auth |
| :--- | :--- | :--- | :--- | :--- |
| **Auth** | POST | `/api/register` | Mendaftarkan akun mahasiswa baru | No |
| | POST | `/api/login` | Login mahasiswa & mengembalikan token | No |
| | POST | `/api/logout` | Mencabut token aktif saat ini | Yes |
| | GET | `/api/profile` | Mengambil detail profil user aktif | Yes |
| | POST | `/api/profile/update` | Memperbarui profil & foto profil (Multipart) | Yes |
| **Feed** | GET | `/api/posts` | Mengambil linimasa postingan (Paginated) | Yes |
| | POST | `/api/posts` | Membuat postingan baru (Teks + Gambar) | Yes |
| | DELETE | `/api/posts/{id}` | Menghapus postingan milik sendiri | Yes |
| | POST | `/api/posts/{id}/like` | Menyukai / membatalkan suka postingan | Yes |
| | GET | `/api/posts/{id}/comments`| Mengambil semua komentar pada postingan | Yes |
| | POST | `/api/posts/{id}/comments`| Menambahkan komentar baru | Yes |
| **Forum**| GET | `/api/categories` | Mengambil semua kategori diskusi | Yes |
| | GET | `/api/forum` | Mengambil daftar topik diskusi (Filter kategori) | Yes |
| | GET | `/api/forum/{id}` | Mengambil topik diskusi & balasan thread | Yes |
| | POST | `/api/forum` | Membuat topik diskusi baru | Yes |
| | POST | `/api/forum/{id}/replies`| Membalas diskusi di topik | Yes |
| **Info** | GET | `/api/announcements` | Mengambil pengumuman (Pinned diutamakan) | Yes |
| **Market**| GET | `/api/marketplace` | Mengambil daftar barang bekas (Paginated) | Yes |
| | POST | `/api/marketplace` | Menjual barang baru (Nama, harga, deskripsi, foto) | Yes |
| | GET | `/api/marketplace/{id}` | Mengambil detail barang | Yes |
| | PUT | `/api/marketplace/{id}/status` | Mengubah status barang (Available/Sold) | Yes |
| | DELETE | `/api/marketplace/{id}` | Menghapus barang jualan milik sendiri | Yes |
| **Chat** | GET | `/api/conversations` | Mengambil daftar percakapan aktif | Yes |
| | GET | `/api/conversations/{id}/messages` | Mengambil riwayat chat dalam percakapan | Yes |
| | POST | `/api/conversations/messages` | Mengirim pesan (Otomatis membuat percakapan baru jika belum ada) | Yes |
| **Notif**| GET | `/api/notifications` | Mengambil riwayat notifikasi user | Yes |
| | POST | `/api/notifications/read` | Menandai semua notifikasi sebagai telah dibaca | Yes |
| **Admin**| GET | `/api/admin/users` | Mengelola & melihat semua user | Yes (Admin)|
| | DELETE | `/api/admin/users/{id}` | Menghapus / memblokir mahasiswa | Yes (Admin)|
| | POST | `/api/admin/announcements` | Membuat pengumuman / event baru | Yes (Admin)|
| | DELETE | `/api/admin/announcements/{id}` | Menghapus pengumuman | Yes (Admin)|

---

## 7. UI Design Flow

1. **Splash & Auth Flow**:
   - `Splash Screen` memverifikasi token di SharedPreferences. Jika valid, langsung menuju `Main Navigation`. Jika tidak, ke `Login Screen`.
   - `Login Screen` & `Register Screen` memiliki validasi format NIM & email kampus.
2. **Main Navigation Flow (Bottom Navigation)**:
   - **Tab 1: Home (Feed)** -> Menampilkan linimasa social feed kampus, tombol buat post, tombol like, dan komentar.
   - **Tab 2: Forum** -> Menampilkan filter kategori di bagian atas dan daftar topik diskusi di bawahnya. Tombol floating "+" untuk membuat topik baru.
   - **Tab 3: Marketplace** -> Grid view foto produk + harga. Filter pencarian barang. Tombol floating "+" untuk memasang iklan barang bekas.
   - **Tab 4: Chat** -> Daftar chat aktif yang diurutkan berdasarkan pesan terbaru. Mengklik chat akan masuk ke halaman percakapan detail.
   - **Tab 5: Profile** -> Detail profil mahasiswa, tombol edit profil, daftar postingan milik sendiri, tombol ganti tema (Dark/Light), dan tombol logout.
3. **Admin Flow (Akses Khusus)**:
   - Jika akun login memiliki peran `role: 'admin'`, tab profil akan menampilkan menu khusus "Panel Admin" untuk membuat pengumuman baru atau memoderasi konten.

---

## 8. Penjelasan Tiap Fitur Secara Detail

- **Autentikasi NIM & Profil**: Mengamankan aplikasi agar hanya digunakan oleh mahasiswa aktif. Pendaftaran mewajibkan input NIM unik, Jurusan, dan Angkatan. Profil dilengkapi dengan visualisasi yang modern dan clean.
- **Feed Kampus (Social Feed)**: Linimasa sosial dinamis mendukung teks dan gambar (diupload ke storage backend). Like status toggle dilakukan secara efisien. Komentar disusun berurutan dengan scroll tak terbatas (pagination).
- **Forum Diskusi**: Tempat mahasiswa bertanya seputar akademik (tugas, dosen) atau non-akademik. Mengelompokkan diskusi ke dalam 4 kategori utama.
- **Informasi Kampus**: Menampilkan pengumuman resmi dan kalender kegiatan kampus. Pengumuman penting dapat disematkan (*pinned*) oleh admin agar selalu muncul di bagian atas linimasa pengumuman.
- **Marketplace Mini**: Fitur jual-beli antar mahasiswa. Pembeli dapat langsung menekan tombol "Hubungi Penjual" yang otomatis membuka percakapan chat pribadi dengan penjual di dalam aplikasi.
- **Sistem Chat Polling**: Chat berjalan secara real-time menggunakan mekanisme **API Polling interval** (setiap 3-4 detik) ketika user berada di halaman detail chat. Ini menghindari kompleksitas server WebSocket namun tetap memberikan efek responsif dan hemat baterai jika dinonaktifkan saat aplikasi diminimize.
- **Sistem Notifikasi**: Setiap interaksi penting (like, komentar baru pada postingan kita, chat masuk, pengumuman dari admin) dicatat di database backend dan ditarik oleh aplikasi untuk memunculkan badge notifikasi merah.

---

## 9. Cara Install & Run Project

### Backend (Menggunakan Docker Compose)
1. Pastikan Docker Daemon berjalan pada sistem Anda.
2. Buka terminal di direktori proyek:
   ```bash
   cd backend
   ```
3. Copy file konfigurasi env:
   ```bash
   cp .env.example .env
   ```
4. Jalankan Docker Compose untuk build & run server:
   ```bash
   docker compose up -d --build
   ```
5. Jalankan composer install, generate key, dan database migration + seeding di dalam container:
   ```bash
   docker compose exec app composer install
   && docker compose exec app php artisan key:generate
   && docker compose exec app php artisan migrate --seed
   ```
6. Backend API sekarang berjalan di `http://localhost:8000`.

### Frontend (Flutter App)
1. Buka root direktori proyek.
2. Unduh semua paket dependensi:
   ```bash
   flutter pub get
   ```
3. Pastikan emulator Android atau perangkat fisik terhubung (`flutter devices`).
4. Jalankan aplikasi:
   ```bash
   flutter run
   ```

---

## 10. Deployment Guide

### Deployment Backend (Production VPS)
1. Sewa VPS Linux Ubuntu 22.04 / 24.04.
2. Install Docker dan Nginx pada VPS.
3. Clone repositori ke VPS, konfigurasikan `.env` produksi (matikan debug mode, atur APP_URL).
4. Gunakan Nginx sebagai reverse proxy untuk mengarahkan port internal container laravel (e.g. `8000`) ke port `80` (HTTP) dan `443` (HTTPS).
5. Konfigurasikan SSL gratis menggunakan Let's Encrypt Certbot:
   ```bash
   sudo certbot --nginx -d api.campusconnect.com
   ```

### Deployment Frontend (Publishing APK)
1. Set up ikon aplikasi di `android/app/src/main/res`.
2. Lakukan build APK release:
   ```bash
   flutter build apk --split-per-abi
   ```
3. File APK yang dihasilkan dapat didownload di `build/app/outputs/flutter-apk/app-release.apk` untuk didistribusikan ke mahasiswa.
