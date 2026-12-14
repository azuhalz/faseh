# Faseh — App Flow & Product Specification

> Dokumen ini merupakan sumber utama (_single source of truth_) untuk pengembangan aplikasi Faseh. Seluruh implementasi frontend, backend, database, dan business logic harus mengikuti spesifikasi ini.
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

| Area           | Technology                                                             |
| -------------- | ---------------------------------------------------------------------- |
| Platform       | iOS                                                                    |
| Language       | Swift                                                                  |
| UI Framework   | SwiftUI                                                                |
| Architecture   | MVVM + Repository Pattern                                              |
| Backend        | Supabase                                                               |
| Authentication | Supabase Auth                                                          |
| Database       | PostgreSQL (Supabase)                                                  |
| File Storage   | Supabase Storage                                                       |
| Backend Logic  | PostgreSQL Functions / RPC dan Supabase Edge Functions jika diperlukan |

Tidak perlu membuat custom Go backend untuk versi awal.

Gunakan Supabase secara langsung dari aplikasi iOS melalui Repository selama kebutuhan keamanan dan business logic tetap terpenuhi.

## 1.3 Architecture Principles

- Gunakan MVVM dengan Repository Pattern.
- Gunakan feature-based folder structure.
- Pisahkan View, ViewModel, Model, dan Repository sesuai tanggung jawabnya.
- View hanya menangani UI dan interaksi pengguna.
- ViewModel mengelola UI state dan business logic yang berkaitan dengan fitur.
- Repository mengelola akses data dan komunikasi dengan Supabase.
- Gunakan Service hanya jika terdapat tanggung jawab terpisah yang benar-benar membutuhkannya.
- Gunakan reusable components.
- Hindari duplikasi business logic.
- Pisahkan UI logic dari business logic.
- Jangan menempatkan seluruh logic di ViewModel atau View.
- Gunakan dependency injection jika memang dibutuhkan.
- Jangan membuat abstraction yang tidak diperlukan.
- Gunakan satu sumber data yang konsisten untuk setiap informasi.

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

Perhitungan streak menggunakan data sesi belajar yang sudah selesai dan timezone perangkat pengguna.

Total Words Learned tidak ditampilkan di Home. Statistik tersebut ditampilkan pada halaman Vocabulary.

# 6. Vocabulary

## 6.1 Vocabulary Dataset

Faseh menggunakan shared vocabulary dataset sebanyak 3.000 kata bahasa Inggris.

Semua pengguna menggunakan master vocabulary yang sama.

Jangan membuat salinan 3.000 kata untuk setiap pengguna.

Urutan dataset mengikuti urutan frekuensi kosakata Oxford. Kata yang lebih umum ditempatkan lebih awal.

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

Kata yang belum memiliki record di `user_word_progress` milik pengguna.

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

### Total Words Learned

Menampilkan jumlah kosakata unik yang sudah pernah dipelajari pengguna.

Satu kata hanya dihitung satu kali, meskipun pengguna mempelajarinya berkali-kali.

Sumber perhitungan adalah jumlah record pada `user_word_progress` milik pengguna.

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

Urutkan berdasarkan `words.id ASC`.

Dataset disusun berdasarkan frekuensi kata Oxford, sehingga kata yang lebih umum dipilih terlebih dahulu.

### Priority 2 — Due Words

Jika jumlah New Words belum mencapai 20, ambil Due Words.

Urutkan berdasarkan:

`next_review_at ASC`

Artinya, kata yang paling lama melewati jadwal review dipilih terlebih dahulu.

Jika memiliki waktu review yang sama, gunakan `words.id ASC` sebagai urutan tambahan.

### Priority 3 — Upcoming Words

Jika jumlah New Words dan Due Words masih belum mencapai 20, ambil Upcoming Words.

Urutkan berdasarkan:

`next_review_at ASC`

Artinya, kata dengan jadwal review paling dekat dipilih terlebih dahulu.

Jika memiliki waktu review yang sama, gunakan `words.id ASC` sebagai urutan tambahan.

Upcoming Words boleh dipelajari lebih awal.

Jika Upcoming Word dipelajari lebih awal, jadwal review selanjutnya dihitung berdasarkan waktu rating aktual, bukan jadwal sebelumnya.

## 7.4 Insufficient Available Words

Jika jumlah kata yang tersedia kurang dari 20, sistem tetap membuat sesi dengan jumlah kata yang tersedia.

Contoh:

- Tersedia 20 kata: sesi berisi 20 kata.
- Tersedia 12 kata: sesi berisi 12 kata.
- Tersedia 3 kata: sesi berisi 3 kata.
- Tidak tersedia kata: kembalikan status `no_words`.

Jangan menduplikasi kata hanya untuk memenuhi target 20.

## 7.5 All Words Learned

Jika seluruh 3.000 kata sudah memiliki progress:

- Tidak ada New Words.
- Sistem memilih Due Words terlebih dahulu.
- Jika Due Words kurang dari 20, sistem mengisi sisanya dengan Upcoming Words.
- Jika seluruh kata masih Upcoming, sistem mengambil kata dengan jadwal review terdekat.

Selama master vocabulary masih berisi kata, sistem dapat mengambil kata dari kategori Due atau Upcoming.

Tidak perlu membuat kondisi khusus bahwa pengguna tidak memiliki kata untuk dipelajari hanya karena seluruh kata sudah pernah dipelajari.

Jika master vocabulary kosong, RPC dapat mengembalikan status `no_words`.

---

# 8. Study Session

## 8.1 Session Creation

Session dibuat secara atomic menggunakan PostgreSQL transaction melalui RPC `start_study_session()`.

Proses:

1. Validasi pengguna yang sedang login menggunakan `auth.uid()`.
2. Lock row pengguna pada `auth.users` menggunakan `FOR UPDATE`.
3. Periksa apakah pengguna memiliki sesi aktif.
4. Jika ada, kembalikan sesi aktif tersebut.
5. Jika tidak ada, pilih maksimal 20 kata berdasarkan prioritas.
6. Buat record di `study_sessions`.
7. Simpan seluruh kata terpilih di `study_session_words`.
8. Simpan posisi setiap kata.
9. Simpan tipe kata: `new` atau `review`.
10. Setiap kata memiliki status awal `pending`.
11. Kembalikan informasi sesi kepada aplikasi.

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

Informasi vocabulary seperti word, meaning, part of speech, dan example sentence tetap dibaca dari tabel `words` berdasarkan `word_id`.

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
| ------ | ----------- |
| Again  | 1 day       |
| Hard   | 2 days      |
| Good   | 7 days      |
| Easy   | 30 days     |

Interval dihitung dari waktu rating berhasil disimpan.

Gunakan timestamp aktual dari server sebagai acuan waktu.

## 9.4 Rating Submission

Ketika pengguna memilih rating, aplikasi memanggil RPC `submit_word_rating()`.

RPC menerima:

- `p_session_id`
- `p_word_id`
- `p_rating`
- `p_timezone`

Proses:

1. Validasi pengguna yang sedang login menggunakan `auth.uid()`.
2. Lock row pengguna pada `auth.users` menggunakan `FOR UPDATE`.
3. Validasi bahwa sesi dimiliki oleh pengguna tersebut.
4. Validasi bahwa sesi masih berstatus `in_progress`.
5. Validasi bahwa kata termasuk dalam session snapshot.
6. Lock record kata pada `study_session_words`.
7. Pastikan kata masih berstatus `pending`.
8. Simpan rating pada `study_session_words`.
9. Buat atau perbarui `user_word_progress`.
10. Perbarui `last_rating`.
11. Perbarui `last_reviewed_at`.
12. Hitung dan perbarui `next_review_at`.
13. Periksa jumlah kata yang sudah selesai.
14. Jika seluruh kata selesai, ubah status sesi menjadi `completed`.
15. Jika sesi selesai, simpan completion metadata dan durasi.
16. Kembalikan hasil operasi kepada aplikasi.

Semua langkah tersebut harus dilakukan dalam satu transaksi.

Jika salah satu langkah gagal, seluruh transaksi harus rollback.

## 9.5 User Word Progress Update

Setelah rating berhasil disimpan:

- `last_rating` diperbarui.
- `last_reviewed_at` diperbarui.
- `next_review_at` dihitung ulang.
- `updated_at` diperbarui.

Jika kata belum pernah memiliki progress, buat record baru.

Jika kata sudah memiliki progress, perbarui record yang sama.

Gunakan composite primary key:

`PRIMARY KEY (user_id, word_id)`

Tidak menggunakan kolom `review_count`.

Jumlah kata yang pernah dipelajari pengguna dihitung dari jumlah record pada `user_word_progress`.

## 9.6 Immediate Persistence

Setiap rating harus langsung disimpan.

Jangan menunggu seluruh sesi selesai.

Jika pengguna sudah menyelesaikan 8 kata, kedelapan rating tersebut harus tetap tersimpan meskipun pengguna keluar dari aplikasi.

## 9.7 Duplicate Submission Prevention

Satu kata dalam satu sesi hanya boleh diselesaikan satu kali.

Backend harus mencegah:

- Rating yang sama diproses berulang kali.
- Progress diperbarui dua kali karena retry.
- Kata completed diproses kembali.
- Request berbeda mengubah rating yang sudah tersimpan.

Jika request dikirim ulang akibat network retry:

### Same Rating

Jika kata sudah completed dan rating yang dikirim sama dengan rating tersimpan:

- Jangan memperbarui progress lagi.
- Jangan menghitung ulang jadwal review.
- Jangan mengubah waktu review.
- Kembalikan respons sukses dengan `already_submitted = true`.

### Different Rating

Jika kata sudah completed tetapi rating yang dikirim berbeda:

- Tolak request.
- Jangan mengubah rating sebelumnya.
- Jangan mengubah user progress.

Validasi status dan locking harus dilakukan di dalam transaksi.

## 9.8 Network Failure

Jika rating gagal disimpan:

- Jangan pindah ke flashcard berikutnya.
- Tetap tampilkan flashcard saat ini.
- Tampilkan pesan error yang sesuai.
- Berikan opsi untuk mencoba kembali.
- Jangan menganggap rating berhasil sebelum server mengonfirmasi.

Jika respons server tidak diterima dan status penyimpanan tidak diketahui, periksa status kata di server sebelum mengirim perubahan kembali.

Jika server mengonfirmasi bahwa rating sudah tersimpan, aplikasi dapat melanjutkan tanpa mengirim perubahan kedua.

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

Sumber: jumlah record pada `study_session_words`.

### New Words

Jumlah kata yang memiliki `word_type = new` pada session snapshot.

### Review Words

Jumlah kata yang memiliki `word_type = review` pada session snapshot.

Jangan menghitung ulang tipe kata berdasarkan progress terbaru.

Gunakan data snapshot dari `study_session_words`.

### Duration

Durasi sesi dihitung berdasarkan:

`completed_at - started_at`

Simpan durasi dalam detik pada `study_sessions.duration_seconds`.

Durasi mencakup waktu ketika aplikasi ditutup atau pengguna meninggalkan sesi.

### Accuracy

Accuracy dihitung dari rating yang diberikan pengguna.

Gunakan sistem poin berikut:

| Rating | Points |
| ------ | -----: |
| Easy   |      5 |
| Good   |      4 |
| Hard   |      3 |
| Again  |      2 |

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

Tampilkan hasil sebagai persentase dengan dua angka desimal jika diperlukan.

**Catatan:** Accuracy merupakan skor berdasarkan penilaian mandiri pengguna, bukan hasil tes objektif yang memverifikasi kemampuan pengguna.

## 10.3 Accuracy Storage

Accuracy hanya ditampilkan pada Session Result.

Jangan menyimpan nilai `accuracy_score` sebagai kolom khusus di database.

Data rating masing-masing kata tetap disimpan di `study_session_words`.

Perhitungan Accuracy dilakukan berdasarkan rating tersebut ketika hasil sesi diminta.

## 10.4 Session Completion

Sesi hanya dapat berubah menjadi completed ketika seluruh kata dalam session snapshot sudah berstatus completed.

Ketika sesi selesai:

- Set `status = completed`.
- Set `completed_at`.
- Set `duration_seconds`.
- Simpan `completion_timezone`.
- Simpan `activity_date`.
- Kembalikan informasi penyelesaian sesi.

Streak dihitung secara terpisah melalui RPC `get_user_learning_stats()`.

`submit_word_rating()` tidak memperbarui counter streak karena streak tidak disimpan sebagai counter di database.

## 10.5 Fetch Session Result

Gunakan RPC `get_study_session_result(p_session_id)` untuk mengambil hasil sesi.

RPC hanya boleh mengembalikan hasil jika:

- Pengguna sudah terautentikasi.
- Sesi dimiliki oleh pengguna yang sedang login.
- Status sesi adalah `completed`.
- Seluruh kata dalam session snapshot sudah completed.

RPC menghitung:

- Total Words
- New Words
- Review Words
- Duration
- Accuracy

Jumlah New Words dan Review Words berasal dari `study_session_words`.

Accuracy dihitung dari rating pada `study_session_words`.

Tidak perlu menyimpan nilai Accuracy secara permanen.

RPC harus dapat dipanggil kembali jika aplikasi mengalami gangguan setelah rating terakhir berhasil disimpan.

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
- Current Streak kembali menjadi 0.
- Setelah pengguna menyelesaikan sesi berikutnya, streak dimulai kembali dari 1.

Contoh:

| Day       | Activity         | Streak |
| --------- | ---------------- | -----: |
| Monday    | Complete session |      1 |
| Tuesday   | Complete session |      2 |
| Wednesday | No activity      |      0 |
| Thursday  | Complete session |      1 |
| Friday    | Complete session |      2 |

## 11.4 Timezone Rules

Gunakan timezone perangkat saat ini untuk menghitung streak.

Setiap kali aplikasi meminta learning statistics, kirim timezone perangkat saat ini ke RPC `get_user_learning_stats(p_timezone)`.

Backend menggunakan timezone tersebut untuk menghitung tanggal lokal dari seluruh `completed_at` pada sesi yang sudah selesai.

Artinya, streak dihitung ulang berdasarkan timezone perangkat saat ini, termasuk riwayat sesi sebelumnya.

Contoh:

- Pengguna menyelesaikan sesi di Indonesia menggunakan WIB.
- Pengguna kemudian bepergian ke Jepang.
- Pengguna menyelesaikan sesi berikutnya menggunakan JST.
- Saat learning statistics diminta, seluruh riwayat `completed_at` dikonversi menggunakan timezone perangkat saat ini.
- Streak dihitung berdasarkan tanggal lokal yang dihasilkan dari timezone tersebut.

Metadata timezone ketika sesi selesai tetap disimpan dan tidak diubah.

Simpan timestamp sebagai `TIMESTAMPTZ` dalam database.

Simpan timezone sebagai identifier yang valid, misalnya `Asia/Jakarta` atau `Asia/Tokyo`, bukan hanya offset seperti `+07:00`.

### Completion Metadata

Ketika sesi selesai, simpan:

- `completion_timezone`: timezone perangkat ketika sesi diselesaikan.
- `activity_date`: tanggal lokal ketika sesi diselesaikan berdasarkan `completion_timezone`.

Kedua nilai tersebut merupakan metadata historis sesi.

Keduanya tidak menjadi sumber utama perhitungan Current Streak.

### Current Streak Calculation

RPC `get_user_learning_stats(p_timezone)` melakukan:

1. Validasi pengguna.
2. Validasi timezone.
3. Mengambil waktu server saat ini.
4. Menghitung tanggal lokal saat ini menggunakan timezone yang dikirim.
5. Mengambil seluruh sesi yang sudah completed milik pengguna.
6. Mengonversi setiap `completed_at` ke tanggal lokal berdasarkan timezone saat ini.
7. Menghilangkan tanggal duplikat.
8. Menghitung rangkaian tanggal aktivitas yang berurutan.
9. Jika aktivitas terakhir bukan hari ini atau kemarin, Current Streak adalah 0.

Satu tanggal lokal hanya dihitung satu kali meskipun pengguna menyelesaikan beberapa sesi pada tanggal tersebut.

## 11.5 Streak Persistence

Streak harus tetap konsisten ketika pengguna:

- Logout.
- Mengganti perangkat.
- Menutup aplikasi.
- Menginstal ulang aplikasi.
- Bepergian ke timezone lain.

Streak dihitung dari data sesi yang tersimpan di Supabase.

Jangan menyimpan Current Streak hanya menggunakan local state atau counter di aplikasi.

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

Berikut struktur tabel utama yang digunakan oleh migration saat ini.

## 13.1 profiles

Menyimpan informasi profil pengguna.

| Column     | Type        | Description                           |
| ---------- | ----------- | ------------------------------------- |
| id         | UUID        | Primary key, references auth.users.id |
| full_name  | TEXT        | Nama pengguna, default empty string   |
| avatar_url | TEXT        | Path atau URL avatar, nullable        |
| created_at | TIMESTAMPTZ | Waktu dibuat                          |
| updated_at | TIMESTAMPTZ | Waktu diperbarui                      |

Relationship:

`profiles.id → auth.users.id`

Satu pengguna memiliki satu profile.

Profile dibuat secara otomatis melalui trigger ketika user baru dibuat di Supabase Auth.

## 13.2 words

Menyimpan master vocabulary.

| Column              | Type        | Description                     |
| ------------------- | ----------- | ------------------------------- |
| id                  | BIGINT      | Primary key, generated identity |
| word                | TEXT        | English word, unique            |
| meaning             | TEXT        | Indonesian meaning              |
| part_of_speech      | TEXT        | Part of speech                  |
| example_sentence    | TEXT        | Example sentence                |
| example_translation | TEXT        | Example translation             |
| created_at          | TIMESTAMPTZ | Waktu dibuat                    |

Tabel ini bersifat global.

Jangan menyalin master vocabulary untuk setiap pengguna.

`id` menggunakan identity column.

Dataset sebaiknya dimasukkan sesuai urutan frekuensi Oxford agar urutan ID dapat digunakan untuk pemilihan New Words.

## 13.3 user_word_progress

Menyimpan progress setiap pengguna untuk setiap kata.

| Column           | Type        | Description              |
| ---------------- | ----------- | ------------------------ |
| user_id          | UUID        | References auth.users.id |
| word_id          | BIGINT      | References words.id      |
| last_rating      | TEXT        | Rating terakhir          |
| next_review_at   | TIMESTAMPTZ | Jadwal review berikutnya |
| last_reviewed_at | TIMESTAMPTZ | Waktu review terakhir    |
| created_at       | TIMESTAMPTZ | Waktu dibuat             |
| updated_at       | TIMESTAMPTZ | Waktu diperbarui         |

Primary key:

`PRIMARY KEY (user_id, word_id)`

Constraint:

- `user_id` references `auth.users(id)`.
- `word_id` references `words(id)`.
- `last_rating` hanya boleh berisi `again`, `hard`, `good`, atau `easy`.

Satu pengguna hanya memiliki satu progress untuk satu kata.

Tidak menggunakan kolom `id`.

Tidak menggunakan kolom `review_count`.

Total Words Learned dihitung dari jumlah record pada `user_word_progress` milik pengguna.

## 13.4 study_sessions

Menyimpan informasi setiap sesi belajar.

| Column              | Type        | Description                               |
| ------------------- | ----------- | ----------------------------------------- |
| id                  | UUID        | Primary key, default gen_random_uuid()    |
| user_id             | UUID        | References auth.users.id                  |
| status              | TEXT        | in_progress / completed                   |
| started_at          | TIMESTAMPTZ | Waktu sesi dimulai                        |
| completed_at        | TIMESTAMPTZ | Waktu sesi selesai, nullable              |
| duration_seconds    | INTEGER     | Durasi sesi dalam detik, nullable         |
| completion_timezone | TEXT        | Timezone saat sesi selesai, nullable      |
| activity_date       | DATE        | Tanggal lokal saat sesi selesai, nullable |
| created_at          | TIMESTAMPTZ | Waktu dibuat                              |

Status sesi hanya boleh:

- `in_progress`
- `completed`

Aturan completion:

Jika `status = in_progress`:

- `completed_at` harus NULL.
- `duration_seconds` harus NULL.
- `completion_timezone` harus NULL.
- `activity_date` harus NULL.

Jika `status = completed`:

- `completed_at` harus NOT NULL.
- `duration_seconds` harus NOT NULL.
- `completion_timezone` harus NOT NULL.
- `activity_date` harus NOT NULL.

Pastikan hanya ada satu sesi `in_progress` untuk setiap pengguna.

Gunakan partial unique index untuk menegakkan aturan tersebut.

Tidak menyimpan kolom:

- `total_words`
- `new_words_count`
- `review_words_count`
- `completed_words_count`
- `accuracy_score`

Jumlah kata dihitung dari `study_session_words`.

Accuracy dihitung dari rating pada `study_session_words`.

## 13.5 study_session_words

Menyimpan snapshot kata yang terdapat dalam setiap sesi.

| Column       | Type        | Description                              |
| ------------ | ----------- | ---------------------------------------- |
| id           | UUID        | Primary key, default gen_random_uuid()   |
| session_id   | UUID        | References study_sessions.id             |
| word_id      | BIGINT      | References words.id                      |
| position     | INTEGER     | Urutan kata                              |
| word_type    | TEXT        | new / review                             |
| status       | TEXT        | pending / completed                      |
| rating       | TEXT        | again / hard / good / easy, nullable     |
| completed_at | TIMESTAMPTZ | Waktu rating berhasil disimpan, nullable |
| created_at   | TIMESTAMPTZ | Waktu dibuat                             |

Constraint:

- `UNIQUE(session_id, word_id)`
- `UNIQUE(session_id, position)`
- `position > 0`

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

Aturan status:

Jika `status = pending`:

- `rating` harus NULL.
- `completed_at` harus NULL.

Jika `status = completed`:

- `rating` harus NOT NULL.
- `completed_at` harus NOT NULL.

Tabel ini merupakan sumber data untuk:

- Urutan kata dalam sesi.
- Tipe kata pada saat sesi dibuat.
- Rating historis.
- Status penyelesaian setiap kata.
- Perhitungan jumlah kata sesi.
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

RPC yang digunakan pada versi database saat ini:

1. `start_study_session()`
2. `submit_word_rating(p_session_id, p_word_id, p_rating, p_timezone)`
3. `get_study_session_result(p_session_id)`
4. `get_user_learning_stats(p_timezone)`

## 15.1 Create or Resume Session

Gunakan RPC:

`start_study_session()`

Tanggung jawab:

- Memvalidasi authentication.
- Mengunci row pengguna untuk mencegah request bersamaan.
- Memeriksa sesi aktif.
- Mengembalikan sesi aktif jika tersedia.
- Memilih maksimal 20 kata jika belum ada sesi aktif.
- Membuat session snapshot.
- Mengembalikan informasi sesi dan kata pending.

Jika tidak ada kata dalam master vocabulary, kembalikan status `no_words`.

Jika sesi aktif ditemukan, jangan membuat sesi baru.

Sesi aktif harus memiliki setidaknya satu kata dan setidaknya satu kata pending. Jika ditemukan sesi aktif yang tidak konsisten, RPC harus mengembalikan error, bukan membuat sesi baru secara diam-diam.

Operasi harus atomic.

## 15.2 Submit Word Rating

Gunakan RPC:

`submit_word_rating(p_session_id, p_word_id, p_rating, p_timezone)`

Tanggung jawab:

- Memvalidasi authentication.
- Mengunci row pengguna.
- Memvalidasi kepemilikan sesi.
- Memvalidasi status sesi.
- Memvalidasi kata dalam session snapshot.
- Memastikan kata masih pending.
- Mencegah duplicate submission.
- Menyimpan rating.
- Membuat atau memperbarui user progress.
- Menghitung jadwal review berikutnya.
- Memeriksa session completion.
- Menyimpan completion metadata ketika sesi selesai.
- Mengembalikan hasil operasi.

RPC menggunakan server timestamp untuk menentukan waktu rating dan jadwal review.

Gunakan row locking dan transaction agar request bersamaan tidak merusak konsistensi data.

RPC tidak memperbarui counter streak.

Streak dihitung melalui `get_user_learning_stats()`.

## 15.3 Get Study Session Result

Gunakan RPC:

`get_study_session_result(p_session_id)`

Tanggung jawab:

- Memvalidasi authentication.
- Memvalidasi kepemilikan sesi.
- Memastikan sesi sudah completed.
- Memastikan seluruh kata dalam snapshot sudah completed.
- Menghitung Total Words.
- Menghitung New Words.
- Menghitung Review Words.
- Mengambil Duration.
- Menghitung Accuracy.

Jumlah kata dan tipe kata harus berasal dari session snapshot.

Accuracy dihitung dari rating yang tersimpan pada `study_session_words`.

Jangan menyimpan Accuracy sebagai kolom khusus.

## 15.4 Get User Learning Stats

Gunakan RPC:

`get_user_learning_stats(p_timezone)`

Tanggung jawab:

- Memvalidasi authentication.
- Memvalidasi timezone.
- Menghitung Total Words Learned.
- Menghitung Current Streak.
- Mengembalikan tanggal lokal saat ini dan timezone yang digunakan.

### Total Words Learned

Hitung jumlah record pada `user_word_progress` milik pengguna.

### Current Streak

Hitung streak dari tanggal lokal seluruh sesi completed.

Gunakan `completed_at` dan konversikan timestamp ke timezone yang dikirim saat RPC dipanggil.

Jangan menggunakan `activity_date` yang tersimpan sebagai sumber utama streak.

`completion_timezone` dan `activity_date` tetap menjadi metadata historis saat sesi selesai.

Jika tanggal aktivitas terakhir bukan hari ini atau kemarin berdasarkan timezone saat ini, Current Streak adalah 0.

Jika ada beberapa sesi completed pada tanggal yang sama, tanggal tersebut hanya dihitung satu kali.

## 15.5 Server Timestamp

Gunakan waktu server untuk:

- `started_at`
- `completed_at`
- `last_reviewed_at`
- `next_review_at`
- `created_at`
- `updated_at`

Jangan menggunakan waktu client sebagai sumber utama untuk menentukan interval review.

Timezone client digunakan untuk menentukan tanggal lokal dan disimpan sebagai metadata ketika sesi selesai.

---

# 16. Security & Row Level Security

Aktifkan Row Level Security (RLS) pada seluruh tabel yang berisi data pengguna.

## 16.1 profiles

Pengguna hanya dapat membaca dan mengubah profile miliknya sendiri.

Kolom yang dapat diperbarui pengguna:

- `full_name`
- `avatar_url`

`id` tidak boleh diubah oleh pengguna.

## 16.2 words

Authenticated users dapat membaca master vocabulary.

Normal users tidak dapat melakukan insert, update, atau delete.

## 16.3 user_word_progress

Pengguna hanya dapat membaca data progress miliknya sendiri.

Perubahan data dilakukan melalui operasi backend yang tervalidasi.

## 16.4 study_sessions

Pengguna hanya dapat membaca sesi miliknya sendiri.

Pengguna tidak boleh mengubah `user_id` atau status sesi secara bebas.

## 16.5 study_session_words

Pengguna hanya dapat membaca detail sesi miliknya sendiri.

Perubahan rating dan status harus dilakukan melalui operasi backend yang tervalidasi.

## 16.6 RPC Security

RPC yang mengubah atau membaca data pengguna harus:

- Memvalidasi `auth.uid()`.
- Memvalidasi kepemilikan data.
- Menggunakan `SECURITY DEFINER` hanya jika diperlukan.
- Menggunakan `SET search_path = ''` dan schema-qualified object references.
- Membatasi hak EXECUTE kepada role yang sesuai.
- Tidak mempercayai user ID dari client.
- Tidak mengekspos data pengguna lain.

RPC yang menggunakan `SECURITY DEFINER` harus memiliki validasi kepemilikan data di dalam function.

## 16.7 General Security Rules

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

Index yang digunakan atau perlu dipertahankan:

### user_word_progress

- Primary key `(user_id, word_id)`.
- Index `(user_id, next_review_at)` untuk pemilihan Due dan Upcoming Words.

### study_sessions

- Partial unique index untuk satu sesi `in_progress` per pengguna.
- Index untuk pencarian sesi completed berdasarkan pengguna dan tanggal aktivitas jika dibutuhkan.

### study_session_words

- Unique `(session_id, word_id)`.
- Unique `(session_id, position)`.

Gunakan index berdasarkan query aktual. Jangan membuat index berlebihan.

Jangan menambahkan index baru hanya karena suatu kolom disebutkan di bagian dokumentasi.

Periksa query plan jika performa menjadi masalah.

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
- Pertahankan sesi sebagai `in_progress`.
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
- Jangan menduplikasi kata.

## 18.6 Less Than 20 Words Available

Buat sesi sesuai jumlah kata yang tersedia.

Jangan menduplikasi kata.

## 18.7 No Words Available

Jika master vocabulary kosong:

- Jangan membuat sesi kosong.
- Kembalikan status `no_words`.
- Tampilkan empty state pada aplikasi.

## 18.8 User Completes Multiple Sessions

Semua sesi tetap disimpan.

Streak hanya menghitung satu aktivitas per tanggal lokal.

## 18.9 User Changes Timezone

Gunakan timezone perangkat saat ini untuk sesi yang diselesaikan berikutnya.

Simpan `completion_timezone` dan `activity_date` sebagai metadata sesi.

Saat learning statistics diminta, hitung ulang tanggal lokal seluruh `completed_at` berdasarkan timezone perangkat saat ini.

Jangan mengubah metadata timezone sesi yang sudah selesai.

## 18.10 User Skips a Day

Jika tidak ada sesi completed pada hari yang diperlukan untuk mempertahankan streak:

- Current Streak menjadi 0 setelah melewati hari tersebut.
- Ketika pengguna kembali dan menyelesaikan sesi penuh, streak dimulai dari 1.

## 18.11 Duplicate Rating Request

Backend harus mencegah kata yang sama diproses dua kali dalam satu sesi.

Jika rating yang dikirim sama dengan rating tersimpan, kembalikan `already_submitted = true` tanpa mengubah progress lagi.

Jika rating berbeda, tolak request.

Tidak ada `review_count` yang perlu ditambah atau dikurangi.

## 18.12 Concurrent Requests

Jika dua request mencoba membuat sesi atau menyelesaikan kata secara bersamaan:

- Gunakan transaction.
- Lock row pengguna terlebih dahulu.
- Gunakan row locking pada data yang relevan.
- Gunakan unique constraint.
- Pastikan hanya satu sesi aktif.
- Pastikan satu kata hanya selesai satu kali.

## 18.13 App Interrupted After Final Rating

Jika rating terakhir berhasil disimpan tetapi aplikasi tidak menerima respons:

- Jangan menganggap sesi masih aktif tanpa memeriksa server.
- Periksa status sesi.
- Jika sudah completed, panggil `get_study_session_result()`.
- Tampilkan Session Result.
- Jangan mengirim rating baru untuk kata yang sama.

## 18.14 Invalid Timezone

Jika timezone yang dikirim client tidak valid:

- RPC harus menolak request yang memerlukan timezone tersebut.
- Jangan menyimpan completion metadata yang tidak valid.
- Jangan menyelesaikan sesi dengan metadata timezone yang tidak valid.

Gunakan identifier timezone IANA yang valid.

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

Struktur berikut merupakan panduan arsitektur project Faseh.

Struktur harus mengikuti prinsip feature-based architecture, MVVM, Repository Pattern, dan separation of concerns.

Folder `supabase/` berada di root repository karena digunakan untuk mengelola konfigurasi Supabase CLI, database migrations, dan kebutuhan backend lainnya. Folder tersebut bukan bagian dari source code aplikasi iOS.

```text
faseh/
│
├── Faseh/
│   ├── Assets.xcassets/
│   │
│   ├── Core/
│   │   ├── Theme/
│   │   │   ├── AppTypography.swift
│   │   │   └── AppSpacing.swift
│   │   │
│   │   ├── Utilities/
│   │   └── Extensions/
│   │
│   ├── Data/
│   │   ├── SupabaseClient.swift
│   │   └── Repositories/
│   │
│   ├── Components/
│   │
│   ├── Features/
│   │   ├── Auth/
│   │   │   ├── Components/
│   │   │   ├── Models/
│   │   │   ├── ViewModels/
│   │   │   └── Views/
│   │   │
│   │   ├── Home/
│   │   │
│   │   ├── Vocabulary/
│   │   │
│   │   ├── Flashcard/
│   │   │
│   │   ├── SessionResult/
│   │   │
│   │   └── Profile/
│   │
│   ├── ContentView.swift
│   └── FasehApp.swift
│
├── supabase/
│   ├── migrations/
│   ├── config.jsonc
│   └── seed.sql
│
├── Faseh.xcodeproj/
├── .gitignore
├── appflow.md
└── rules.md
```

## 20.1 Folder Responsibilities

### Core/

Berisi infrastruktur dan kode pendukung yang digunakan oleh beberapa fitur aplikasi.

Contoh:

- `Theme/`: typography dan spacing.
- `Utilities/`: helper dan utility functions.
- `Extensions/`: reusable Swift extensions.

Jangan menempatkan Supabase Client di dalam `Core/`.

### Data/

Berisi konfigurasi data source dan implementasi akses data aplikasi.

#### SupabaseClient.swift

Berisi konfigurasi dan inisialisasi Supabase Client yang digunakan bersama oleh Repository.

Gunakan satu instance Supabase Client yang konsisten.

Jangan membuat instance Supabase Client terpisah di setiap fitur tanpa kebutuhan yang jelas.

#### Repositories/

Repository menjadi perantara antara ViewModel dan data source.

Tanggung jawab Repository:

- Mengambil data dari Supabase.
- Menyimpan atau memperbarui data.
- Menjalankan RPC.
- Mengubah response backend menjadi model aplikasi jika diperlukan.
- Menangani kebutuhan data access yang berkaitan dengan fitur.

Repository tidak bertanggung jawab mengelola tampilan atau UI state.

#### Services/

Folder ini bersifat opsional.

Buat `Services/` hanya jika terdapat proses atau integrasi eksternal yang memiliki tanggung jawab terpisah dari Repository.

Jangan membuat folder ini hanya untuk mengikuti pola arsitektur.

### Components/

Berisi reusable UI components yang digunakan oleh beberapa fitur.

### Features/

Berisi implementasi setiap fitur aplikasi.

Setiap fitur dapat memiliki folder:

- `Models/`
- `ViewModels/`
- `Views/`
- `Components/`

Buat folder tersebut hanya jika memang diperlukan oleh fitur terkait.

Jangan membuat folder kosong hanya untuk mengikuti contoh struktur.

### supabase/

Berada di root repository dan digunakan untuk kebutuhan backend Supabase.

Contoh:

- `migrations/`: database migrations.
- `config.jsonc`: konfigurasi Supabase CLI.
- `seed.sql`: data awal database jika diperlukan.

Folder ini tidak dimasukkan ke dalam target source code aplikasi iOS.

## 20.2 Architecture Guidelines

Alur komunikasi data utama:

`View → ViewModel → Repository → Supabase Client → Supabase Backend`

Ketentuan:

- View hanya bertanggung jawab terhadap UI dan interaksi pengguna.
- ViewModel mengelola UI state dan business logic yang berkaitan dengan fitur.
- Repository mengelola akses dan pengambilan data.
- Supabase Client digunakan oleh Repository untuk berkomunikasi dengan Supabase.
- Service hanya digunakan jika terdapat tanggung jawab terpisah yang memang diperlukan.
- Database migrations dikelola melalui Supabase CLI.

Model bertanggung jawab merepresentasikan data atau domain entity. Model tidak melakukan komunikasi langsung dengan Supabase.

Tidak semua fitur harus memiliki Model, ViewModel, Repository, atau Service sendiri.

Jangan membuat folder, file, atau abstraction yang belum memiliki kebutuhan jelas.

Struktur project dapat berkembang sesuai kebutuhan implementasi, tetapi tetap harus mengikuti prinsip separation of concerns dan feature-based architecture.

# 21. Implementation Guidelines for AI Developers

AI developer yang mengerjakan Faseh harus mengikuti aturan berikut:

1. Baca seluruh dokumen ini sebelum mengimplementasikan fitur.
2. Periksa struktur project dan kode yang sudah ada.
3. Jangan membuat ulang komponen yang sudah tersedia.
4. Jangan mengubah file yang tidak berkaitan dengan kebutuhan.
5. Pertahankan arsitektur MVVM dengan Repository Pattern.
6. Gunakan feature-based folder structure.
7. Pisahkan UI, business logic, dan data access.
8. Gunakan Repository sebagai perantara ViewModel dengan Supabase.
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

| Area                 | Final Decision                                  |
| -------------------- | ----------------------------------------------- |
| Platform             | Native iOS                                      |
| UI                   | SwiftUI                                         |
| Architecture         | MVVM + Repository Pattern                       |
| Backend              | Supabase                                        |
| Authentication       | Email and Password                              |
| Vocabulary Dataset   | 3,000 words                                     |
| Session Target       | 20 words                                        |
| Session Selection    | New → Due → Upcoming                            |
| New Word Order       | words.id ASC                                    |
| Due Word Order       | next_review_at ASC                              |
| Upcoming Word Order  | next_review_at ASC                              |
| Insufficient Words   | Use available words                             |
| Active Session       | Maximum one per user                            |
| Session Resume       | Resume existing session                         |
| Manual Cancel        | Not available                                   |
| Manual Restart       | Not available                                   |
| Manual Finish        | Not available                                   |
| Rating Persistence   | Immediately                                     |
| Again                | 1 day                                           |
| Hard                 | 2 days                                          |
| Good                 | 7 days                                          |
| Easy                 | 30 days                                         |
| Total Words Learned  | Count of user_word_progress records             |
| Accuracy             | Display only on Session Result                  |
| Accuracy Storage     | Not stored as a dedicated database column       |
| Streak               | Requires one completed session per activity day |
| Missed Day           | Current Streak resets to 0                      |
| Timezone             | Current device timezone for streak calculation  |
| Completion Timezone  | Saved as session metadata                       |
| Study History UI     | Not included                                    |
| Session History Data | Persisted in database                           |
| Speaking Practice    | Coming Soon                                     |
| Review Count         | Not used                                        |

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
