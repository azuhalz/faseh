# Faseh — App Flow & Product Specification

> Dokumen ini merupakan sumber utama (*single source of truth*) untuk pengembangan aplikasi Faseh. Seluruh implementasi frontend, backend, database, dan business logic harus mengikuti spesifikasi ini.
>
> Jika ada kebutuhan yang belum dijelaskan, jangan membuat asumsi yang mengubah perilaku produk. Tanyakan terlebih dahulu.

---

# 1. Project Overview

## 1.1 About Faseh

Faseh adalah aplikasi pembelajaran kosakata bahasa Inggris menggunakan metode flashcard dan spaced repetition.

Nama Faseh merupakan permainan kata dari kata "Fasih".

Tujuan utama aplikasi:
- Membantu pengguna mempelajari kosakata bahasa Inggris.
- Membantu pengguna mengingat kosakata melalui spaced repetition.
- Memberikan pengalaman belajar yang sederhana dan konsisten.
- Membantu pengguna membangun kebiasaan belajar setiap hari.

## 1.2 Technology Stack

| Area | Technology |
|---|---|
| Platform | iOS |
| Language | Swift |
| UI Framework | SwiftUI |
| Architecture | MVVM |
| Backend | Supabase |
| Authentication | Supabase Auth |
| Database | PostgreSQL (Supabase) |
| File Storage | Supabase Storage |
| Backend Logic | PostgreSQL Functions / RPC dan Supabase Edge Functions jika diperlukan |

Tidak perlu membuat custom Go backend untuk versi awal.

Gunakan Supabase secara langsung dari aplikasi iOS selama kebutuhan keamanan dan business logic tetap terpenuhi.

## 1.3 Architecture Principles

- Gunakan MVVM.
- Gunakan feature-based folder structure.
- Pisahkan View, ViewModel, Model, dan service sesuai tanggung jawabnya.
- Gunakan reusable components.
- Hindari duplikasi business logic.
- Pisahkan UI logic dari business logic.
- Jangan menempatkan seluruh logic di ViewModel atau View.
- Gunakan dependency injection jika memang dibutuhkan.
- Jangan membuat abstraction yang tidak diperlukan.
- Gunakan satu sumber data yang konsisten untuk setiap informasi.

---

# 2. Product Scope

## 2.1 Version 1

Fitur yang tersedia pada versi pertama:

1. Authentication
2. Home
3. Memorize Vocabulary
4. Flashcard Learning
5. Spaced Repetition
6. Session Result
7. User Profile
8. Learning Streak
9. Total Words Learned

## 2.2 Future Features

Fitur berikut belum termasuk dalam implementasi versi pertama:

- AI Speaking Practice
- AI Conversation
- AI Avatar
- Advanced Learning Analytics
- Study History page

Fitur Practice Speaking dapat ditampilkan sebagai Coming Soon.

Jangan membangun backend atau database untuk fitur masa depan sebelum benar-benar dibutuhkan.

---

# 3. Authentication

## 3.1 Authentication Method

Gunakan Supabase Auth dengan:

- Email and Password

Google Sign-In tidak termasuk dalam versi pertama.

## 3.2 Authentication Flow

Alur pengguna:

1. Pengguna membuka aplikasi.
2. Aplikasi memeriksa authentication session.
3. Jika pengguna sudah login, tampilkan Home.
4. Jika belum login, tampilkan halaman Login.
5. Pengguna dapat melakukan Register.
6. Setelah registrasi berhasil, pengguna mengikuti konfigurasi email confirmation sesuai pengaturan Supabase.
7. Setelah autentikasi berhasil, pengguna dapat masuk ke Home.

## 3.3 Password Management

Gunakan Supabase Auth untuk:

- Register
- Login
- Logout
- Reset Password
- Change Password

Jangan menyimpan password di tabel `profiles` atau tabel custom lainnya.

## 3.4 Security

- Gunakan `auth.users` sebagai sumber identitas pengguna.
- Gunakan `auth.uid()` untuk memverifikasi pengguna yang sedang login.
- Jangan mempercayai `user_id` yang dikirim oleh client tanpa validasi.
- Jangan pernah menempatkan Supabase Service Role Key di aplikasi iOS.

---

# 4. User Profile

## 4.1 Profile Information

Profile berisi:

- Full Name
- Email
- Avatar

Email bersifat read-only pada UI saat ini.

Pengguna dapat:

- Mengubah nama.
- Mengubah avatar.
- Mengubah password.
- Logout.

## 4.2 Profile Storage

Gunakan tabel `profiles` untuk menyimpan informasi profil.

Avatar disimpan di Supabase Storage.

Database hanya menyimpan path atau URL avatar, bukan binary image.

## 4.3 Profile Relationship

Setiap profile harus memiliki relasi satu-ke-satu dengan `auth.users`.

`profiles.id` menggunakan UUID yang sama dengan `auth.users.id`.

---

# 5. Home

Home merupakan halaman utama setelah pengguna berhasil login.

## 5.1 Home Content

Home menampilkan:

- Greeting
- Profile button
- Current Streak
- Total Words Learned
- Memorize Vocabulary
- Practice Speaking

## 5.2 Home Navigation

Memorize Vocabulary membuka halaman Vocabulary.

Practice Speaking menampilkan halaman Coming Soon.

Profile button membuka halaman Profile.

Tidak menggunakan bottom tab bar.

## 5.3 Home Statistics

### Current Streak

Menampilkan jumlah hari berturut-turut pengguna menyelesaikan minimal satu sesi belajar penuh.

### Total Words Learned

Menampilkan jumlah kosakata unik yang sudah pernah dipelajari pengguna.

Satu kata hanya dihitung satu kali, meskipun pengguna mempelajarinya berkali-kali.

Sumber perhitungan adalah data `user_word_progress`.

---

# 6. Vocabulary

## 6.1 Vocabulary Dataset

Faseh menggunakan shared vocabulary dataset sebanyak 3.000 kata bahasa Inggris.

Semua pengguna menggunakan master vocabulary yang sama.

Jangan membuat salinan 3.000 kata untuk setiap pengguna.

## 6.2 Word Information

Setiap vocabulary memiliki informasi:

- Word
- Indonesian Meaning
- Part of Speech
- Example Sentence
- Example Translation

Contoh:

**Word:** Blue

**Meaning:** Biru

**Part of Speech:** Adjective

**Example Sentence:** Your car is blue.

**Example Translation:** Mobilmu berwarna biru.

## 6.3 Word Access

- Pengguna yang sudah login dapat membaca master vocabulary.
- Pengguna biasa tidak dapat menambah, mengubah, atau menghapus master vocabulary.
- Pengelolaan master vocabulary dilakukan melalui proses administratif yang aman.

## 6.4 Word Categories

Setiap kata memiliki salah satu status berikut berdasarkan progress pengguna:

### New Word

Kata yang belum pernah memiliki progress untuk pengguna.

Kata baru belum dihitung sebagai learned sampai rating pertamanya berhasil disimpan.

### Review Word

Kata yang sudah memiliki progress sebelumnya.

### Due Word

Review Word yang waktu review berikutnya sudah tiba.

Kondisi:

`next_review_at <= current_timestamp`

### Upcoming Word

Review Word yang waktu review berikutnya belum tiba.

Kondisi:

`next_review_at > current_timestamp`

---

# 7. Memorize Vocabulary

## 7.1 Vocabulary Page

Halaman Vocabulary menampilkan:

- Total Words Learned
- Start Study

Pengguna tidak dapat memilih jumlah kata per sesi.

Target normal setiap sesi adalah 20 kata.

## 7.2 Start Study

Ketika pengguna menekan Start Study:

1. Sistem memeriksa apakah pengguna memiliki sesi aktif.
2. Jika ada sesi aktif, pengguna melanjutkan sesi tersebut.
3. Jika tidak ada sesi aktif, sistem memilih kata untuk sesi baru.
4. Sistem membuat session snapshot.
5. Pengguna diarahkan ke flashcard pertama yang masih pending.

Hanya boleh ada satu sesi aktif per pengguna.

## 7.3 Session Word Selection

Target sesi adalah 20 kata.

Urutan prioritas pemilihan kata:

1. New Words
2. Due Words
3. Upcoming Words

### Priority 1 — New Words

Pilih kata yang belum memiliki record di `user_word_progress`.

### Priority 2 — Due Words

Jika jumlah New Words belum mencapai 20, ambil Due Words.

Urutkan berdasarkan `next_review_at ASC`.

Artinya, kata yang paling lama melewati jadwal review dipilih terlebih dahulu.

### Priority 3 — Upcoming Words

Jika jumlah New Words dan Due Words masih belum mencapai 20, ambil Upcoming Words.

Urutkan berdasarkan `next_review_at ASC`.

Artinya, kata dengan jadwal review paling dekat dipilih terlebih dahulu.

Upcoming Words boleh dipelajari lebih awal.

Jika Upcoming Word dipelajari lebih awal, jadwal review selanjutnya dihitung berdasarkan waktu rating aktual, bukan jadwal sebelumnya.

## 7.4 Insufficient Available Words

Jika jumlah kata yang tersedia kurang dari 20, sistem tetap membuat sesi dengan jumlah kata yang tersedia.

Contoh:

- Tersedia 20 kata: sesi berisi 20 kata.
- Tersedia 12 kata: sesi berisi 12 kata.
- Tersedia 3 kata: sesi berisi 3 kata.
- Tidak tersedia kata: tampilkan empty state bahwa tidak ada kata untuk dipelajari saat ini.

Jangan menduplikasi kata hanya untuk memenuhi target 20.

## 7.5 All Words Learned

Jika seluruh 3.000 kata sudah memiliki progress:

- Tidak ada New Words.
- Sistem memilih Due Words terlebih dahulu.
- Jika Due Words kurang dari 20, sistem mengisi sisanya dengan Upcoming Words.
- Jika seluruh kata masih Upcoming, sistem dapat mengambil kata dengan jadwal review terdekat.
- Jika seluruh kata tidak tersedia untuk dipilih, tampilkan empty state.

---

# 8. Study Session

## 8.1 Session Creation

Session harus dibuat secara atomic menggunakan PostgreSQL transaction atau RPC.

Proses:

1. Validasi pengguna yang sedang login.
2. Periksa apakah pengguna memiliki sesi aktif.
3. Jika ada, kembalikan sesi aktif tersebut.
4. Jika tidak ada, pilih maksimal 20 kata berdasarkan prioritas.
5. Buat record di `study_sessions`.
6. Simpan seluruh kata terpilih di `study_session_words`.
7. Simpan posisi setiap kata.
8. Simpan tipe kata: `new` atau `review`.
9. Setiap kata memiliki status awal `pending`.
10. Kembalikan informasi sesi kepada aplikasi.

Pembuatan sesi dan pemilihan kata harus berada dalam satu transaksi.

Jika proses gagal, jangan meninggalkan sesi atau session words yang tidak lengkap.

## 8.2 Session Snapshot

Ketika sesi dibuat, seluruh kata yang dipilih harus disimpan sebagai snapshot.

Snapshot meliputi:

- Word ID
- Position
- Word Type
- Status

Tujuannya agar urutan dan isi sesi tidak berubah ketika pengguna melanjutkan sesi.

Jangan melakukan pemilihan ulang kata saat resume.

## 8.3 Session Status

Status sesi:

- `in_progress`
- `completed`

Status setiap kata:

- `pending`
- `completed`

## 8.4 Session Rules

- Satu pengguna hanya boleh memiliki satu sesi aktif.
- Sesi tidak dapat dibatalkan secara manual.
- Tidak ada tombol Cancel.
- Tidak ada tombol Restart.
- Tidak ada tombol Finish manual.
- Sesi selesai otomatis setelah seluruh kata dalam sesi mendapatkan rating yang berhasil disimpan.

Jika sesi berisi kurang dari 20 kata, sesi tetap selesai ketika seluruh kata yang dipilih sudah selesai dipelajari.

## 8.5 Session Interruption

Pengguna dapat meninggalkan aplikasi kapan saja.

Contoh:

Pengguna memiliki sesi 20 kata.

Pengguna berhasil menyelesaikan 8 kata, kemudian menutup aplikasi.

Status:

- 8 kata: completed
- 12 kata: pending
- Sesi: in_progress

Ketika pengguna kembali:

- Sistem mengambil sesi aktif yang sama.
- Sistem tidak membuat sesi baru.
- Sistem tidak memilih ulang kata.
- Sistem melanjutkan dari kata pending berikutnya.
- Rating 8 kata sebelumnya tetap tersimpan.

Sesi tetap dapat dilanjutkan meskipun pengguna baru kembali beberapa hari kemudian.

## 8.6 Cross-Device Session

Progress sesi disimpan di Supabase.

Jika pengguna logout lalu login dari perangkat lain:

- Sesi aktif tetap tersedia.
- Kata yang sudah selesai tidak diulang.
- Kata pending dapat dilanjutkan.
- Progress tetap konsisten.

---

# 9. Flashcard Learning

## 9.1 Flashcard Front

Bagian depan flashcard menampilkan:

- English Word

Pengguna menekan kartu untuk melihat informasi berikutnya.

## 9.2 Flashcard Back

Bagian belakang menampilkan:

- Indonesian Meaning
- Part of Speech
- Example Sentence
- Example Translation

Setelah melihat arti kata, pengguna dapat memberikan rating.

## 9.3 Rating Options

Pengguna dapat memilih:

- Again
- Hard
- Good
- Easy

Setiap rating memiliki interval review tetap.

| Rating | Next Review |
|---|---|
| Again | 1 day |
| Hard | 2 days |
| Good | 7 days |
| Easy | 30 days |

Interval dihitung dari waktu rating berhasil disimpan.

Gunakan timestamp aktual dari server sebagai acuan waktu.

## 9.4 Rating Submission

Ketika pengguna memilih rating:

1. Aplikasi mengirim rating ke backend.
2. Backend memvalidasi sesi.
3. Backend memvalidasi kepemilikan kata dalam sesi.
4. Backend memastikan kata masih berstatus pending.
5. Backend menyimpan rating.
6. Backend membuat atau memperbarui `user_word_progress`.
7. Backend memperbarui jumlah kata yang selesai.
8. Backend memeriksa apakah seluruh kata dalam sesi sudah selesai.
9. Jika semua selesai, backend mengubah status sesi menjadi completed.
10. Backend mengembalikan hasil operasi kepada aplikasi.

Semua langkah tersebut harus dilakukan dalam satu transaksi.

Jika salah satu langkah gagal, seluruh transaksi harus rollback.

## 9.5 User Word Progress Update

Setelah rating berhasil disimpan:

- `last_rating` diperbarui.
- `review_count` bertambah satu.
- `last_reviewed_at` diperbarui.
- `next_review_at` dihitung ulang.

Jika kata belum pernah memiliki progress, buat record baru.

Jika kata sudah memiliki progress, perbarui record yang sama.

Gunakan unique constraint pada `(user_id, word_id)`.

## 9.6 Immediate Persistence

Setiap rating harus langsung disimpan.

Jangan menunggu seluruh sesi selesai.

Jika pengguna sudah menyelesaikan 8 kata, kedelapan rating tersebut harus tetap tersimpan meskipun pengguna keluar dari aplikasi.

## 9.7 Duplicate Submission Prevention

Satu kata dalam satu sesi hanya boleh diselesaikan satu kali.

Backend harus mencegah:

- Rating yang sama tersimpan dua kali.
- `review_count` bertambah dua kali karena retry.
- Kata completed diproses kembali.

Gunakan validasi status kata dan mekanisme transaksi yang aman.

Jika request dikirim ulang akibat network retry, backend harus memeriksa status tersimpan sebelum melakukan perubahan.

## 9.8 Network Failure

Jika rating gagal disimpan:

- Jangan pindah ke flashcard berikutnya.
- Tetap tampilkan flashcard saat ini.
- Tampilkan pesan error yang sesuai.
- Berikan opsi untuk mencoba kembali.
- Jangan menganggap rating berhasil sebelum server mengonfirmasi.

Jika respons server tidak diterima dan status penyimpanan tidak diketahui, periksa status kata di server sebelum mengirim perubahan kembali.

---

# 10. Session Result

## 10.1 Navigation Flow

Alur:

`Flashcard → Rating → Next Flashcard → Session Completed → Session Result → Home`

Setelah sesi selesai, pengguna diarahkan ke Session Result.

Tidak ada tombol untuk langsung memulai sesi baru dari halaman hasil.

Pengguna kembali ke Home terlebih dahulu.

## 10.2 Result Information

Session Result menampilkan:

- Total Words
- New Words
- Review Words
- Duration
- Accuracy

### Total Words

Jumlah seluruh kata yang terdapat dalam sesi.

### New Words

Jumlah kata yang memiliki `word_type = new` pada session snapshot.

### Review Words

Jumlah kata yang memiliki `word_type = review` pada session snapshot.

Jangan menghitung ulang tipe kata berdasarkan progress terbaru.

Gunakan data snapshot dari `study_session_words`.

### Duration

Durasi sesi dihitung berdasarkan:

`completed_at - started_at`

Simpan durasi dalam detik jika diperlukan untuk kebutuhan UI atau statistik.

### Accuracy

Accuracy dihitung dari rating yang diberikan pengguna.

Gunakan sistem poin berikut:

| Rating | Points |
|---|---:|
| Easy | 5 |
| Good | 4 |
| Hard | 3 |
| Again | 2 |

Formula:

`Accuracy = (Total Points / Maximum Possible Points) × 100`

Maximum Possible Points:

`Total Words × 5`

Contoh:

- Easy: 10 kata = 50 poin.
- Good: 5 kata = 20 poin.
- Hard: 3 kata = 9 poin.
- Again: 2 kata = 4 poin.

Total poin = 83.

Maximum possible points = 20 × 5 = 100.

Accuracy = 83%.

Jika sesi hanya memiliki 10 kata, maximum possible points adalah 50.

Contoh: total poin 40 dari 50 berarti Accuracy 80%.

Tampilkan hasil sebagai persentase.

**Catatan:** Accuracy merupakan skor berdasarkan penilaian mandiri pengguna, bukan hasil tes objektif yang memverifikasi kemampuan pengguna.

## 10.3 Accuracy Storage

Accuracy hanya ditampilkan pada Session Result.

Jangan menyimpan nilai `accuracy_score` sebagai kolom khusus di database.

Data rating masing-masing kata tetap disimpan di `study_session_words`.

Perhitungan Accuracy dilakukan berdasarkan rating tersebut ketika hasil sesi ditampilkan.

## 10.4 Session Completion

Sesi hanya dapat berubah menjadi completed ketika seluruh kata dalam session snapshot sudah berstatus completed.

Ketika sesi selesai:

- Set `status = completed`.
- Set `completed_at`.
- Simpan atau hitung durasi sesi.
- Perbarui streak.
- Kembalikan informasi hasil sesi.

---

# 11. Learning Streak

## 11.1 Streak Rule

Streak bertambah jika pengguna menyelesaikan minimal satu sesi penuh dalam satu hari.

Sesi normal berisi 20 kata.

Jika sesi berisi kurang dari 20 kata karena keterbatasan kata yang tersedia, menyelesaikan seluruh kata yang dipilih tetap dihitung sebagai menyelesaikan satu sesi penuh.

Menyelesaikan sebagian sesi tidak menambah streak.

## 11.2 Multiple Sessions

Jika pengguna menyelesaikan beberapa sesi dalam satu hari:

- Hari tersebut tetap dihitung satu hari aktif.
- Streak hanya bertambah satu kali untuk hari tersebut.

## 11.3 Missed Day

Jika pengguna melewatkan satu hari:

- Streak terputus.
- Streak kembali menjadi 0.
- Setelah pengguna menyelesaikan sesi berikutnya, streak dimulai kembali dari 1.

Contoh:

| Day | Activity | Streak |
|---|---|---:|
| Monday | Complete session | 1 |
| Tuesday | Complete session | 2 |
| Wednesday | No activity | 0 |
| Thursday | Complete session | 1 |
| Friday | Complete session | 2 |

## 11.4 Timezone Rules

Gunakan timezone perangkat saat ini untuk menentukan tanggal aktivitas.

Ketika pengguna menyelesaikan sesi:

1. Aplikasi mengirim timezone perangkat saat itu.
2. Backend memvalidasi dan menyimpan timezone.
3. Backend menentukan tanggal aktivitas berdasarkan timezone tersebut.
4. Backend memperbarui streak berdasarkan tanggal aktivitas.
5. Data sesi tetap menyimpan timezone saat sesi diselesaikan.

Contoh:

- Pengguna menyelesaikan sesi di Indonesia menggunakan WIB.
- Pengguna kemudian bepergian ke Jepang.
- Pengguna menyelesaikan sesi berikutnya menggunakan JST.
- Aktivitas berikutnya menggunakan timezone perangkat yang baru.
- Data sesi sebelumnya tetap menyimpan WIB.

Simpan timestamp sebagai `TIMESTAMPTZ` dalam database.

Simpan timezone sebagai identifier yang valid, misalnya `Asia/Jakarta` atau `Asia/Tokyo`, bukan hanya offset seperti `+07:00`.

Gunakan tanggal lokal berdasarkan timezone saat sesi selesai untuk menentukan hari aktivitas.

## 11.5 Streak Persistence

Streak harus tetap tersimpan ketika pengguna:

- Logout.
- Mengganti perangkat.
- Menutup aplikasi.
- Menginstal ulang aplikasi.

Streak tidak boleh hanya disimpan menggunakan local state.

---

# 12. Study History

Tidak ada halaman Study History pada versi pertama.

Namun, data sesi belajar tetap harus disimpan di database.

Data tersebut diperlukan untuk:

- Session Result.
- Melacak sesi yang sedang berlangsung.
- Melanjutkan sesi yang terputus.
- Menghitung streak.
- Menyimpan riwayat rating setiap kata.
- Mendukung kemungkinan fitur statistik di masa depan.

Jangan menghapus data sesi yang sudah selesai hanya karena tidak ada halaman Study History.

---

# 13. Database Design

Database harus mengikuti prinsip normalisasi dan menjaga konsistensi data.

Berikut tabel utama yang dibutuhkan.

## 13.1 profiles

Menyimpan informasi profil pengguna.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key, references auth.users.id |
| full_name | TEXT | Nama pengguna |
| avatar_url | TEXT | Path atau URL avatar |
| created_at | TIMESTAMPTZ | Waktu dibuat |
| updated_at | TIMESTAMPTZ | Waktu diperbarui |

Relasi:

`profiles.id → auth.users.id`

Satu pengguna memiliki satu profile.

## 13.2 words

Menyimpan master vocabulary.

| Column | Type | Description |
|---|---|---|
| id | BIGINT | Primary key |
| word | TEXT | English word |
| meaning | TEXT | Indonesian meaning |
| part_of_speech | TEXT | Part of speech |
| example_sentence | TEXT | Example sentence |
| example_translation | TEXT | Example translation |
| created_at | TIMESTAMPTZ | Waktu dibuat |

Tabel ini bersifat global.

Jangan menyalin master vocabulary untuk setiap pengguna.

## 13.3 user_word_progress

Menyimpan progress setiap pengguna untuk setiap kata.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| user_id | UUID | References auth.users.id |
| word_id | BIGINT | References words.id |
| last_rating | TEXT | Rating terakhir |
| review_count | INTEGER | Jumlah rating yang berhasil disimpan |
| next_review_at | TIMESTAMPTZ | Jadwal review berikutnya |
| last_reviewed_at | TIMESTAMPTZ | Waktu review terakhir |
| created_at | TIMESTAMPTZ | Waktu dibuat |
| updated_at | TIMESTAMPTZ | Waktu diperbarui |

Constraint:

`UNIQUE(user_id, word_id)`

Satu pengguna hanya memiliki satu progress untuk satu kata.

Total Words Learned dihitung dari jumlah record pengguna pada tabel ini.

## 13.4 study_sessions

Menyimpan informasi setiap sesi belajar.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| user_id | UUID | References auth.users.id |
| status | TEXT | in_progress / completed |
| total_words | INTEGER | Total kata dalam sesi |
| new_words_count | INTEGER | Jumlah New Words |
| review_words_count | INTEGER | Jumlah Review Words |
| completed_words_count | INTEGER | Jumlah kata yang selesai |
| started_at | TIMESTAMPTZ | Waktu sesi dimulai |
| completed_at | TIMESTAMPTZ | Waktu sesi selesai |
| duration_seconds | INTEGER | Durasi sesi |
| completion_timezone | TEXT | Timezone saat sesi selesai |
| activity_date | DATE | Tanggal aktivitas berdasarkan timezone saat sesi selesai |
| created_at | TIMESTAMPTZ | Waktu dibuat |

Constraint:

`total_words = new_words_count + review_words_count`

Status sesi hanya boleh:

- `in_progress`
- `completed`

Pastikan hanya ada satu sesi `in_progress` untuk setiap pengguna.

Gunakan partial unique index untuk menegakkan aturan tersebut.

Tidak perlu menyimpan `accuracy_score`.

## 13.5 study_session_words

Menyimpan snapshot kata yang terdapat dalam setiap sesi.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| session_id | UUID | References study_sessions.id |
| word_id | BIGINT | References words.id |
| position | INTEGER | Urutan kata |
| word_type | TEXT | new / review |
| status | TEXT | pending / completed |
| rating | TEXT | again / hard / good / easy |
| completed_at | TIMESTAMPTZ | Waktu rating berhasil disimpan |
| created_at | TIMESTAMPTZ | Waktu dibuat |

Constraint:

- `UNIQUE(session_id, word_id)`
- `UNIQUE(session_id, position)`

Status:

- `pending`
- `completed`

Word Type:

- `new`
- `review`

Rating:

- `again`
- `hard`
- `good`
- `easy`

Tabel ini merupakan sumber data untuk:

- Urutan kata dalam sesi.
- Tipe kata pada saat sesi dibuat.
- Rating historis.
- Status penyelesaian setiap kata.
- Perhitungan Accuracy.

---

# 14. Database Relationships

Relasi utama:

`auth.users`
- One-to-one dengan `profiles`.
- One-to-many dengan `user_word_progress`.
- One-to-many dengan `study_sessions`.

`words`
- One-to-many dengan `user_word_progress`.
- One-to-many dengan `study_session_words`.

`study_sessions`
- One-to-many dengan `study_session_words`.

`user_word_progress`
- Satu record untuk setiap kombinasi pengguna dan kata.

Jangan menyimpan data yang sama secara tidak perlu di beberapa tabel.

Namun, session snapshot tetap harus disimpan agar histori sesi tidak berubah ketika progress pengguna berubah.

---

# 15. Backend Business Logic

Business logic yang berhubungan dengan konsistensi data harus dijalankan secara aman di backend/database.

## 15.1 Create or Resume Session

Buat satu fungsi/RPC untuk memulai atau melanjutkan sesi.

Tanggung jawab:

- Memvalidasi authentication.
- Memeriksa sesi aktif.
- Memilih kata.
- Membuat session snapshot.
- Mengembalikan sesi yang benar.

Operasi harus atomic.

## 15.2 Submit Word Rating

Buat satu fungsi/RPC untuk menyimpan rating.

Tanggung jawab:

- Memvalidasi kepemilikan sesi.
- Memvalidasi status sesi.
- Memvalidasi kepemilikan kata dalam sesi.
- Memastikan kata masih pending.
- Menyimpan rating.
- Membuat atau memperbarui user progress.
- Memperbarui completed word count.
- Memeriksa session completion.
- Memperbarui streak jika sesi selesai.

Operasi harus atomic.

## 15.3 Streak Calculation

Streak harus dihitung di backend agar hasil konsisten antarperangkat.

Gunakan tanggal aktivitas lokal yang disimpan ketika sesi selesai.

Pastikan penyelesaian beberapa sesi pada tanggal aktivitas yang sama tidak membuat streak bertambah berulang kali.

## 15.4 Server Timestamp

Gunakan waktu server untuk:

- `started_at`
- `completed_at`
- `last_reviewed_at`
- `next_review_at`
- `created_at`
- `updated_at`

Jangan menggunakan waktu client sebagai sumber utama untuk menentukan interval review.

Timezone client hanya digunakan untuk menentukan tanggal aktivitas dan disimpan sebagai metadata sesi saat selesai.

---

# 16. Security & Row Level Security

Aktifkan Row Level Security (RLS) pada seluruh tabel yang berisi data pengguna.

## 16.1 profiles

Pengguna hanya dapat membaca dan mengubah profile miliknya sendiri.

## 16.2 words

Authenticated users dapat membaca master vocabulary.

Normal users tidak dapat melakukan insert, update, atau delete.

## 16.3 user_word_progress

Pengguna hanya dapat membaca data progress miliknya sendiri.

Perubahan data harus dilakukan melalui operasi backend yang tervalidasi.

## 16.4 study_sessions

Pengguna hanya dapat membaca sesi miliknya sendiri.

Pengguna tidak boleh mengubah `user_id` atau status sesi secara bebas.

## 16.5 study_session_words

Pengguna hanya dapat membaca detail sesi miliknya sendiri.

Perubahan rating dan status harus dilakukan melalui operasi backend yang tervalidasi.

## 16.6 General Security Rules

- Gunakan `auth.uid()` untuk identitas pengguna.
- Jangan percaya `user_id` dari request client.
- Jangan expose Service Role Key.
- Validasi seluruh input.
- Gunakan foreign key.
- Gunakan unique constraint.
- Gunakan check constraint untuk nilai status dan rating.
- Gunakan transaction untuk operasi yang melibatkan beberapa tabel.
- Jangan mengandalkan validasi UI sebagai satu-satunya perlindungan.

---

# 17. Indexing & Performance

Tambahkan index sesuai kebutuhan query.

Index yang perlu dipertimbangkan:

### user_word_progress

- `(user_id, word_id)` — unique.
- `(user_id, next_review_at)` — pemilihan Due dan Upcoming Words.

### study_sessions

- `(user_id, status)` — pencarian sesi aktif.
- `(user_id, completed_at)` — data sesi selesai.

Tambahkan partial unique index untuk membatasi satu sesi aktif per pengguna.

### study_session_words

- `(session_id, position)` — pengambilan kata berdasarkan urutan.
- `(session_id, status)` — pencarian kata pending.

Gunakan index berdasarkan query aktual. Jangan membuat index berlebihan.

---

# 18. Edge Cases

Implementasi harus menangani kondisi berikut.

## 18.1 User Has Active Session

Jika pengguna menekan Start Study ketika sesi aktif masih tersedia:

- Jangan membuat sesi baru.
- Kembalikan sesi aktif.
- Lanjutkan dari kata pending berikutnya.

## 18.2 User Closes App During Session

- Simpan rating yang sudah berhasil.
- Pertahankan kata pending.
- Pertahankan sesi sebagai in_progress.
- Lanjutkan sesi ketika aplikasi dibuka kembali.

## 18.3 User Logs Out During Session

- Jangan menghapus sesi.
- Jangan menghapus progress.
- Setelah login kembali, sesi dapat dilanjutkan.

## 18.4 Network Failure During Rating

- Jangan pindah ke kata berikutnya.
- Jangan menganggap rating berhasil.
- Periksa status server sebelum retry.
- Cegah duplikasi progress.

## 18.5 All Words Have Been Learned

- Tidak ada New Words.
- Pilih Due Words.
- Jika belum cukup, isi dengan Upcoming Words.

## 18.6 Less Than 20 Words Available

Buat sesi sesuai jumlah kata yang tersedia.

Jangan menduplikasi kata.

## 18.7 No Words Available

Tampilkan empty state.

Jangan membuat sesi kosong.

## 18.8 User Completes Multiple Sessions

Semua sesi tetap disimpan.

Streak hanya bertambah satu kali untuk tanggal aktivitas yang sama.

## 18.9 User Changes Timezone

Gunakan timezone perangkat saat ini untuk sesi yang diselesaikan berikutnya.

Jangan mengubah timezone yang sudah tersimpan pada sesi sebelumnya.

## 18.10 User Skips a Day

Streak terputus.

Ketika pengguna kembali dan menyelesaikan sesi penuh, streak dimulai dari 1.

## 18.11 Duplicate Rating Request

Backend harus mencegah kata yang sama diproses dua kali dalam satu sesi.

Jangan menambah `review_count` dua kali.

## 18.12 Concurrent Requests

Jika dua request mencoba membuat sesi atau menyelesaikan kata secara bersamaan:

- Gunakan transaction.
- Gunakan row locking jika diperlukan.
- Gunakan unique constraint.
- Pastikan hanya satu sesi aktif.
- Pastikan satu kata hanya selesai satu kali.

---

# 19. UI & Design Guidelines

## 19.1 Design Direction

Faseh menggunakan desain:

- Simple
- Elegant
- Minimalist
- Clean
- Modern

## 19.2 Visual Style

- Sky blue sebagai warna utama.
- Navy untuk teks utama.
- White dan pale blue untuk background.
- Rounded cards.
- Subtle shadows.
- Spacing yang konsisten.
- Hindari tampilan terlalu ramai.

## 19.3 UI Architecture

- Gunakan reusable components.
- Warna disimpan secara terpusat di Assets.xcassets.
- Typography disimpan di `Core/Theme/AppTypography.swift`.
- Spacing disimpan di `Core/Theme/AppSpacing.swift`.
- Komponen reusable berada di folder `Components/`.
- Gunakan feature-based folder structure.

Jangan membuat komponen baru jika komponen yang sudah tersedia dapat digunakan kembali.

## 19.4 Navigation

Tidak menggunakan bottom tab bar.

Jangan membuat Navigation Manager atau AppRoute enum tanpa kebutuhan yang jelas.

Pertahankan struktur navigasi yang sederhana dan sesuai dengan flow aplikasi.

---

# 20. Suggested Project Structure

Struktur berikut merupakan panduan arsitektur. Sesuaikan dengan struktur project yang sudah ada dan jangan merusak implementasi yang telah berjalan.

```text
Faseh/
├── App/
│
├── Core/
│   ├── Theme/
│   │   ├── AppTypography.swift
│   │   └── AppSpacing.swift
│   │
│   ├── Network/
│   ├── Supabase/
│   ├── Utilities/
│   └── Extensions/
│
├── Components/
│
├── Features/
│   ├── Authentication/
│   │   ├── Login/
│   │   ├── Register/
│   │   └── ResetPassword/
│   │
│   ├── Home/
│   │
│   ├── Vocabulary/
│   │
│   ├── StudySession/
│   │
│   ├── SessionResult/
│   │
│   └── Profile/
│
└── Resources/
```

Setiap feature dapat memiliki Model, View, dan ViewModel sesuai kebutuhan.

Jangan membuat file kosong atau layer yang tidak diperlukan.

---

# 21. Implementation Guidelines for AI Developers

AI developer yang mengerjakan Faseh harus mengikuti aturan berikut:

1. Baca seluruh dokumen ini sebelum mengimplementasikan fitur.
2. Periksa struktur project dan kode yang sudah ada.
3. Jangan membuat ulang komponen yang sudah tersedia.
4. Jangan mengubah file yang tidak berkaitan dengan kebutuhan.
5. Pertahankan arsitektur MVVM.
6. Gunakan feature-based folder structure.
7. Pisahkan UI, business logic, dan data access.
8. Gunakan Supabase sebagai backend utama.
9. Pastikan database memiliki constraint dan RLS yang sesuai.
10. Operasi multi-tabel harus atomic.
11. Jangan mengandalkan client untuk menjaga integritas data.
12. Jangan menyimpan password secara manual.
13. Jangan menyimpan Accuracy sebagai kolom khusus.
14. Jangan membuat halaman Study History pada versi pertama.
15. Jangan menambahkan fitur yang belum termasuk scope tanpa persetujuan.
16. Tangani loading, empty state, error, dan network failure.
17. Jangan menganggap request berhasil sebelum mendapatkan konfirmasi yang valid.
18. Gunakan nama file dan tipe yang jelas serta konsisten.
19. Hindari overengineering.
20. Jika terdapat keputusan produk yang belum jelas, tanyakan sebelum mengimplementasikan.

## Code Change Guidelines

Setiap perubahan kode harus:

- Memiliki tanggung jawab yang jelas.
- Tidak menduplikasi logic.
- Menggunakan reusable components jika sesuai.
- Memiliki error handling yang tepat.
- Tidak merusak fitur yang sudah berjalan.
- Dapat diuji secara terpisah jika memungkinkan.

Jika memberikan perubahan kode:

- Sebutkan path file.
- Berikan kode lengkap untuk file yang perlu diganti.
- Jelaskan perubahan secara singkat.
- Sertakan langkah pengujian.
- Berikan saran commit message jika perubahan akan di-push.

Jangan mengklaim build atau test berhasil jika belum benar-benar dijalankan.

---

# 22. Final Product Rules Summary

Berikut aturan inti yang tidak boleh berubah tanpa keputusan baru.

| Area | Final Decision |
|---|---|
| Platform | Native iOS |
| UI | SwiftUI |
| Architecture | MVVM |
| Backend | Supabase |
| Authentication | Email and Password |
| Vocabulary Dataset | 3,000 words |
| Session Target | 20 words |
| Session Selection | New → Due → Upcoming |
| Insufficient Words | Use available words |
| Active Session | Maximum one per user |
| Session Resume | Resume existing session |
| Manual Cancel | Not available |
| Manual Restart | Not available |
| Manual Finish | Not available |
| Rating Persistence | Immediately |
| Again | 1 day |
| Hard | 2 days |
| Good | 7 days |
| Easy | 30 days |
| Total Words Learned | Unique words with saved progress |
| Accuracy | Display only on Session Result |
| Accuracy Storage | Not stored as a dedicated database column |
| Streak | Requires one completed session per activity day |
| Missed Day | Streak resets to 0 |
| Timezone | Current device timezone |
| Timezone Storage | Save timezone at session completion |
| Study History UI | Not included |
| Session History Data | Persisted in database |
| Speaking Practice | Coming Soon |

---

# 23. Final Instruction

Faseh harus tetap menjadi aplikasi belajar kosakata yang sederhana, konsisten, dan mudah digunakan.

Prioritas utama implementasi adalah:

1. Data integrity.
2. Correct spaced repetition.
3. Reliable session persistence.
4. Accurate streak calculation.
5. Secure authentication and user data.
6. Simple and consistent user experience.

Jangan mengorbankan konsistensi data demi menyederhanakan implementasi.

Dokumen ini menjadi acuan utama pengembangan Faseh versi pertama.
