# Faseh — Development Rules

Dokumen ini berisi aturan dan standar pengembangan aplikasi Faseh. Semua AI coding assistant dan developer wajib mengikuti aturan ini ketika membuat, mengubah, atau memperbaiki kode.

Tujuan utama:

- Menghasilkan kode yang clean, modular, dan mudah dipelihara.
- Menerapkan separation of concerns dengan benar.
- Menghindari duplikasi kode.
- Menjaga konsistensi UI dan pengalaman pengguna.
- Menggunakan MVVM dan Repository Pattern secara konsisten.
- Menghasilkan aplikasi dengan kualitas yang layak untuk portfolio profesional iOS Developer.

---

## 1. Architecture & Project Structure

Gunakan aturan arsitektur berikut:

- Gunakan SwiftUI sebagai framework utama untuk UI.
- Gunakan MVVM (Model-View-ViewModel) sebagai architectural pattern.
- Gunakan Repository Pattern untuk memisahkan data access dari ViewModel.
- Gunakan Feature-Based Folder Structure.
- Setiap fitur harus memiliki tanggung jawab yang jelas.
- Pisahkan View, ViewModel, dan Model sesuai tanggung jawabnya.
- Jangan mencampurkan business logic ke dalam View.
- Jangan menempatkan seluruh Model atau ViewModel dalam satu folder global.
- Gunakan folder `Core/` untuk shared infrastructure, design system, utilities, dan konfigurasi aplikasi.
- Gunakan folder `Data/` untuk konfigurasi data source dan repository.
- Gunakan folder `Components/` untuk reusable UI components.
- Tempatkan implementasi berdasarkan fitur di dalam `Features/`.
- Gunakan Service hanya jika terdapat tanggung jawab terpisah yang benar-benar membutuhkannya.
- Hindari membuat abstraksi atau layer tambahan yang belum diperlukan.

### Folder Responsibilities

- `Core/`: komponen infrastruktur dan kode pendukung yang digunakan bersama.
- `Data/`: konfigurasi data source dan implementasi repository.
- `Features/`: implementasi setiap fitur aplikasi.
- `Components/`: reusable UI components.
- `Resources/`: resource aplikasi yang bukan bagian dari implementasi fitur.

Jangan membuat folder atau file kosong hanya untuk mengikuti contoh struktur.

## 2. Modularity & Separation of Concerns

- Setiap file, class, struct, dan function harus memiliki tanggung jawab yang jelas.
- Terapkan Single Responsibility Principle.
- Pisahkan UI, business logic, data access, dan navigation.
- View hanya bertanggung jawab terhadap tampilan dan interaksi pengguna.
- ViewModel mengelola UI state dan business logic yang berkaitan dengan fitur.
- Repository bertanggung jawab terhadap akses dan pengambilan data.
- Model merepresentasikan data atau domain entity.
- Hindari membuat satu file dengan terlalu banyak tanggung jawab.
- Hindari View yang terlalu panjang dan kompleks.
- Pecah View menjadi subviews jika membantu meningkatkan keterbacaan dan penggunaan ulang.
- Gunakan dependency injection jika diperlukan untuk mengurangi ketergantungan antar komponen.
- Hindari ketergantungan antar fitur yang tidak diperlukan.

## 3. Reusable Components

- Prioritaskan penggunaan reusable components untuk elemen UI yang digunakan berulang kali.
- Sebelum membuat komponen baru, periksa terlebih dahulu apakah komponen serupa sudah tersedia.
- Jangan membuat komponen baru jika komponen yang sudah ada dapat digunakan kembali.
- Jika ditemukan komponen yang memiliki fungsi serupa, pertimbangkan untuk menggunakan atau mengembangkan komponen yang sudah ada.
- Simpan reusable UI components di `/Components`.
- Komponen harus fleksibel, mudah digunakan, dan tidak memiliki ketergantungan pada satu halaman tertentu tanpa alasan yang jelas.
- Hindari membuat reusable component secara berlebihan untuk elemen yang hanya digunakan sekali dan tidak membutuhkan abstraksi.

## 4. Design System & UI Consistency

### Colors

- Semua warna aplikasi harus dikelola melalui `Assets.xcassets`.
- Jangan menuliskan nilai warna secara langsung di dalam View.
- Jangan membuat definisi warna baru di Swift file jika warna tersebut seharusnya dikelola melalui Assets.
- Gunakan warna yang sudah tersedia di Assets.
- Sebelum menambahkan warna baru, periksa apakah warna yang dibutuhkan sudah tersedia.
- Gunakan nama warna yang konsisten dan mudah dipahami.
- Jika warna baru memang diperlukan, tambahkan melalui Assets terlebih dahulu.

### Typography

- Gunakan typography yang konsisten di seluruh aplikasi.
- Gunakan `AppTypography.swift` sebagai tempat pengelolaan font dan text styles.
- Jangan menentukan ukuran dan weight font secara acak di setiap View jika sudah tersedia style yang sesuai.
- Gunakan semantic text styles jika memungkinkan.

### Spacing & Layout

- Gunakan spacing yang konsisten.
- Kelola nilai spacing yang sering digunakan melalui `AppSpacing.swift`.
- Hindari penggunaan padding dan frame secara berlebihan.
- Pastikan layout responsif terhadap berbagai ukuran layar iPhone.

### UI Components

- Pertahankan gaya visual Faseh yang minimalis, bersih, dan elegan.
- Gunakan identitas visual Sky Blue, putih, dan dark navy.
- Gunakan corner radius, shadow, border, dan spacing secara konsisten.
- Hindari dekorasi yang tidak memberikan nilai pada pengalaman pengguna.
- Jangan mengubah desain yang sudah disetujui tanpa instruksi.

## 5. SwiftUI Development

- Gunakan pendekatan deklaratif SwiftUI.
- Utamakan native SwiftUI components sebelum menggunakan library eksternal.
- Gunakan `@State`, `@Binding`, `@Observable`, dan property wrappers lainnya sesuai kebutuhan dan tanggung jawabnya.
- Pisahkan state UI dari business logic.
- Jangan menggunakan `@State` untuk menyimpan business logic yang seharusnya berada di ViewModel.
- Hindari penggunaan `AnyView` kecuali benar-benar diperlukan.
- Hindari penggunaan nested conditional views yang terlalu kompleks.
- Gunakan `private` untuk property atau function yang tidak perlu diakses dari luar.
- Hindari force unwrap (`!`) kecuali ada jaminan yang benar-benar aman.
- Gunakan `#Preview` untuk mempermudah proses pengembangan dan pemeriksaan UI.

## 6. ViewModel & Business Logic

- ViewModel bertanggung jawab mengelola state dan business logic yang berkaitan dengan View.
- View harus fokus pada tampilan dan interaksi pengguna.
- ViewModel tidak boleh berisi query database secara langsung.
- ViewModel tidak boleh mengakses Supabase SDK secara langsung.
- Gunakan Repository untuk mengakses dan mengelola data dari sumber eksternal.
- ViewModel berkomunikasi dengan Repository melalui dependency yang sesuai.
- Gunakan Service hanya jika terdapat proses bisnis atau integrasi eksternal yang memang membutuhkan tanggung jawab terpisah.
- Gunakan `async/await` untuk operasi asynchronous.
- Tangani loading, success, empty, dan error states dengan benar.
- Hindari duplikasi business logic antar ViewModel.
- Pastikan perubahan state dapat diamati oleh View secara konsisten.

## 7. Model & Data Management

- Gunakan Swift struct atau class sesuai kebutuhan.
- Utamakan `struct` untuk model data yang tidak membutuhkan reference semantics.
- Gunakan nama property yang jelas dan konsisten.
- Pisahkan domain models dari data transfer models jika struktur keduanya memang berbeda.
- Hindari menyimpan data yang sama di beberapa tempat tanpa alasan.
- Gunakan `Codable` jika model perlu dikonversi dari atau ke format JSON.
- Jangan mencampurkan representasi data backend dengan kebutuhan tampilan UI secara berlebihan.
- Model tidak bertanggung jawab melakukan komunikasi langsung dengan Supabase.

## 8. Supabase Integration

- Gunakan Supabase sebagai backend dan PostgreSQL database.
- Simpan konfigurasi dan inisialisasi Supabase Client di dalam `Data/`, menggunakan satu lokasi yang konsisten, yaitu `Data/SupabaseClient.swift`.
- Gunakan `Data/Repositories/` untuk mengelola akses data dan komunikasi dengan Supabase.
- Gunakan `Data/Services/` hanya jika terdapat layanan eksternal atau proses khusus yang membutuhkan tanggung jawab terpisah.
- Jangan membuat folder `Services/` jika belum ada kebutuhan nyata.
- Jangan mengakses Supabase secara langsung dari View.
- Jangan mengakses Supabase SDK secara langsung dari ViewModel.
- ViewModel berkomunikasi dengan Repository melalui dependency yang sesuai.
- Repository menggunakan Supabase Client untuk mengambil atau mengubah data.
- Gunakan Supabase Auth untuk autentikasi pengguna.
- Gunakan Row Level Security (RLS) untuk melindungi data pengguna.
- Pastikan pengguna hanya dapat mengakses data yang menjadi haknya.
- Jangan pernah menyimpan service role key atau secret key di aplikasi iOS.
- Jangan menuliskan credential, password, token, atau informasi sensitif secara hardcoded.
- Tangani kegagalan koneksi dan error dari Supabase dengan baik.
- Gunakan RPC untuk operasi database yang membutuhkan validasi dan konsistensi transaksi di backend.
- Jangan memindahkan business logic penting ke client jika logic tersebut harus dijamin oleh database.

### Supabase Project Files

Folder `supabase/` di root repository digunakan untuk kebutuhan Supabase CLI, seperti:

- Database migrations.
- Seed data.
- Supabase CLI configuration.

Folder tersebut bukan bagian dari source code aplikasi iOS dan tidak boleh ditempatkan di dalam `Faseh/`.

### Data Access Flow

Alur komunikasi data utama:

`View → ViewModel → Repository → Supabase Client → Supabase Backend`

Service dapat digunakan jika memang diperlukan:

`ViewModel → Service → Repository / External API`

Ketentuan:

- View tidak berkomunikasi langsung dengan Repository atau Supabase Client.
- ViewModel tidak mengelola query database.
- Repository menjadi batas antara business logic aplikasi dan data source.
- Supabase Client digunakan oleh Repository untuk berkomunikasi dengan backend.
- Service bukan layer wajib dan tidak boleh dibuat hanya untuk menambah abstraksi.

## 9. Naming Convention

Gunakan standar penamaan Swift yang konsisten.

- Gunakan `UpperCamelCase` untuk nama type, struct, class, enum, dan protocol.
- Gunakan `lowerCamelCase` untuk property, function, dan variable.
- Gunakan akhiran `View` untuk SwiftUI View.
- Gunakan akhiran `ViewModel` untuk ViewModel.
- Gunakan nama yang menjelaskan fungsi dan tanggung jawab file.
- Hindari singkatan yang tidak umum.
- Hindari nama yang terlalu pendek atau tidak memiliki makna.

Contoh:

- `LoginView.swift`
- `LoginViewModel.swift`
- `VocabularyWord.swift`
- `SupabaseClient.swift`
- `VocabularyRepository.swift`

## 10. Code Quality & Clean Code

- Tulis kode yang sederhana, jelas, dan mudah dibaca.
- Utamakan readability daripada membuat kode sesingkat mungkin.
- Hindari duplikasi kode (DRY — Don't Repeat Yourself).
- Hindari overengineering.
- Jangan membuat abstraction, protocol, class, atau function yang belum memiliki kebutuhan jelas.
- Hindari magic numbers dan magic strings.
- Gunakan constants atau konfigurasi terpusat untuk nilai yang digunakan berulang.
- Hindari komentar yang hanya mengulang apa yang sudah jelas dari kode.
- Tambahkan komentar jika ada logic yang kompleks atau keputusan teknis yang tidak langsung terlihat.
- Hapus kode yang tidak digunakan, dead code, dan debugging statements sebelum menyelesaikan pekerjaan.
- Jangan mengorbankan keterbacaan hanya demi mengurangi jumlah baris kode.

## 11. Error Handling & Asynchronous Operations

- Semua operasi asynchronous harus memiliki error handling yang sesuai.
- Gunakan `do-catch` jika diperlukan.
- Jangan mengabaikan error secara diam-diam.
- Jangan menggunakan `try?` jika kegagalan operasi perlu diketahui atau ditangani.
- Tampilkan feedback yang sesuai kepada pengguna ketika operasi gagal.
- Hindari menjalankan operasi asynchronous berulang kali tanpa kebutuhan.
- Perhatikan cancellation dan lifecycle task pada SwiftUI.
- Pastikan UI tidak mengalami state yang tidak konsisten ketika operasi asynchronous selesai.

## 12. UI/UX & Accessibility

- Pastikan tampilan konsisten dengan desain Faseh yang sudah disetujui.
- Gunakan layout yang mendukung berbagai ukuran layar iPhone.
- Jangan menggunakan fixed dimensions jika layout adaptif lebih sesuai.
- Pastikan tombol dan input mudah digunakan.
- Berikan visual feedback untuk interaksi pengguna.
- Gunakan loading indicator ketika aplikasi sedang memproses data.
- Sediakan empty state dan error state jika diperlukan.
- Gunakan accessibility labels untuk elemen UI yang membutuhkan deskripsi tambahan.
- Jangan mengandalkan warna saja untuk menyampaikan informasi penting.

## 13. Testing & Verification

- Pastikan kode dapat di-compile sebelum menyelesaikan pekerjaan.
- Jalankan aplikasi dan periksa perubahan UI setelah melakukan slicing.
- Periksa kemungkinan regression pada fitur yang sudah ada.
- Buat unit tests untuk business logic yang penting, terutama spaced repetition dan pemilihan vocabulary.
- Jangan menganggap implementasi berhasil hanya karena tidak terdapat error saat menulis kode.
- Jangan menghapus atau melemahkan test hanya agar build berhasil.

## 14. AI Coding Workflow

Sebelum menulis atau mengubah kode:

1. Periksa struktur project dan file yang sudah tersedia.
2. Baca implementasi terkait sebelum membuat perubahan.
3. Periksa apakah reusable component atau fungsi serupa sudah tersedia.
4. Pahami tanggung jawab setiap fitur.
5. Tentukan file yang memang perlu dibuat atau diubah.

Saat melakukan implementasi:

1. Ikuti struktur folder dan aturan arsitektur yang sudah ditentukan.
2. Gunakan komponen dan design tokens yang sudah tersedia.
3. Hindari mengubah file yang tidak berkaitan dengan pekerjaan.
4. Jangan membuat duplikasi implementasi.
5. Jangan mengubah desain atau behavior yang sudah disetujui tanpa alasan dan instruksi.

Setelah implementasi:

1. Periksa kembali seluruh perubahan.
2. Pastikan tidak ada duplikasi atau kode yang tidak diperlukan.
3. Pastikan tidak ada error atau warning baru yang dapat dihindari.
4. Jalankan build atau test yang relevan.
5. Laporkan file yang dibuat, diubah, dan alasan perubahannya.
6. Jelaskan jika ada bagian yang belum selesai atau belum dapat diverifikasi.

**Penting:** Jangan mengasumsikan struktur atau implementasi file yang belum diperiksa. Selalu gunakan kode yang sudah ada sebagai dasar sebelum melakukan perubahan.

---

## 15. General Principles

Prioritaskan prinsip berikut dalam setiap pengembangan Faseh:

1. Clean Code
2. Separation of Concerns
3. Single Responsibility Principle
4. Don't Repeat Yourself (DRY)
5. Reusability
6. Maintainability
7. Readability
8. Simplicity over Complexity

**Prinsip utama:**

Tulis kode yang bukan hanya berfungsi, tetapi juga terstruktur, konsisten, mudah dipahami, dan mudah dikembangkan oleh developer lain.
