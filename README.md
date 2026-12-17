<div align="center">

<img src="web/icons/Icon-192.png" alt="Logo SiFinance" width="110">

# SiFinance

**Spend wise. life nice.**

Aplikasi mobile dan web untuk mengelola keuangan pribadi, dengan pencatatan manual, AI Chat, dan Voice Logging.

![Flutter](https://img.shields.io/badge/Flutter-3.47%2B-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?style=flat-square&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Auth%20%2B%20PostgreSQL-3ECF8E?style=flat-square&logo=supabase&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-22%2B-339933?style=flat-square&logo=nodedotjs&logoColor=white)
![Gemini](https://img.shields.io/badge/Gemini-flash--lite-8E75B2?style=flat-square&logo=googlegemini&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-0A66FF?style=flat-square)

[![Fitur](https://img.shields.io/badge/Lihat-Fitur-0A66FF?style=for-the-badge)](#3-fitur-dan-status)
[![Jalankan](https://img.shields.io/badge/Cara-Menjalankan-16A34A?style=for-the-badge)](#6-menjalankan-aplikasi)
[![Login](https://img.shields.io/badge/Tutorial-Login-F59E0B?style=for-the-badge)](#7-tutorial-login)
[![Arsitektur](https://img.shields.io/badge/Lihat-Arsitektur-7C3AED?style=for-the-badge)](#4-arsitektur)

<img src="assets/images/onboarding_manage_money.png" alt="Ilustrasi SiFinance" width="340">

</div>

SiFinance membantu pengguna mencatat pemasukan dan pengeluaran, menetapkan batas anggaran per kategori, melihat ringkasan dan grafik pengeluaran, serta bertanya kepada asisten AI tentang data keuangannya sendiri. Aplikasi dibangun dengan Flutter dan Supabase. Fitur AI berjalan di server Node.js terpisah yang memanggil model Gemini.

Repositori ini adalah implementasi dari prototipe desain SiFinance ([Framer](https://sifinance.framer.website/) dan Figma). Proyek ini dikerjakan sebagai tugas kuliah kelompok.

> [!TIP]
> Ingin langsung mencoba? Jalankan `flutter pub get`, lalu `flutter run -d chrome`. Mode demo tidak butuh akun maupun konfigurasi. Panduan login ada di [bagian 7](#7-tutorial-login).

## Daftar isi

1. [Latar belakang dan tujuan](#1-latar-belakang-dan-tujuan)
2. [Manfaat dan nilai bisnis](#2-manfaat-dan-nilai-bisnis)
3. [Fitur dan status](#3-fitur-dan-status)
4. [Arsitektur](#4-arsitektur)
5. [Teknologi](#5-teknologi)
6. [Menjalankan aplikasi](#6-menjalankan-aplikasi)
7. [Tutorial login](#7-tutorial-login)
8. [Database dan Supabase](#8-database-dan-supabase)
9. [AI Chat dan Voice Logging](#9-ai-chat-dan-voice-logging)
10. [Pengujian](#10-pengujian)
11. [Struktur proyek](#11-struktur-proyek)
12. [Keterbatasan dan rencana pengembangan](#12-keterbatasan-dan-rencana-pengembangan)
13. [Dokumentasi dan tautan](#13-dokumentasi-dan-tautan)

## 1. Latar belakang dan tujuan

Pengeluaran kecil seperti biaya parkir dan makan mudah terlupakan, karena mencatatnya berarti membuka aplikasi, memilih kategori, lalu mengetik nominal satu per satu. Ketika catatan tidak konsisten, pengguna sulit melihat pola pengeluaran dan menilai apakah anggaran masih sesuai dengan kondisi sebenarnya.

Kegiatan needfinding dengan sembilan partisipan memperlihatkan dua kesulitan utama: mencatat transaksi secara konsisten, dan menyadari ke mana uang dialokasikan. Jumlah partisipan itu cukup untuk menggali kebutuhan, tetapi tidak cukup untuk menggeneralisasi perilaku seluruh pengguna.

### Tujuan aplikasi

| | Tujuan |
| --- | --- |
| ⚡ | Memperpendek langkah pencatatan lewat form manual, AI Chat (teks dan gambar), dan Voice Logging. |
| 📊 | Menampilkan kondisi keuangan secara ringkas di Beranda, Dashboard, dan Histori. |
| 🎯 | Membantu pengguna menjaga pengeluaran dalam batas anggaran per kategori. |
| 🔒 | Memisahkan data setiap akun sehingga pengguna hanya melihat datanya sendiri. |

Target pengguna adalah mahasiswa yang mengelola uang bulanan, pekerja dengan pengeluaran harian yang beragam, dan orang yang baru mulai mencatat keuangan.

> [!NOTE]
> Batasan lingkup. Data berasal dari input pengguna, tanpa integrasi dengan rekening bank atau dompet digital. AI membantu mencatat dan menjelaskan data, dan tidak mengambil keputusan finansial atas nama pengguna. Fitur keluarga baru berupa fondasi tabel `family_group`, antarmukanya belum dibuat.

## 2. Manfaat dan nilai bisnis

> [!NOTE]
> Repositori ini belum memuat model monetisasi. Nilai bisnis di bawah ini adalah potensi yang dapat didemonstrasikan oleh aplikasi, dan belum diukur pada pengguna nyata.

| Aspek | Manfaat | Dukungan di aplikasi |
| --- | --- | --- |
| ⚡ Pencatatan lebih cepat | Hambatan mencatat lebih rendah, sehingga data pengguna lebih lengkap. | Catat manual, AI Chat, dan Voice Logging dengan konfirmasi sebelum disimpan. |
| 📊 Visibilitas pengeluaran | Pengguna melihat pola per bulan dan per kategori tanpa menghitung sendiri. | Dashboard dengan filter periode, serta Histori dengan filter tanggal dan kategori. |
| 🎯 Kontrol anggaran | Pengguna memantau batas, pemakaian, sisa, dan persentase tiap kategori. | Budget per kategori dengan periode mingguan, bulanan, atau tahunan. |
| 💬 Tanya jawab bahasa alami | Pengguna bertanya langsung, tanpa membaca grafik. | AI Chat membaca ringkasan transaksi dan budget milik akun yang sedang masuk. |
| 🔒 Privasi data | Setiap akun hanya dapat mengakses datanya sendiri. | Supabase Auth dan Row Level Security (RLS). Kunci AI hanya ada di server. |
| 💸 Biaya pengembangan | Satu basis kode untuk Android, iOS, web, dan desktop. Backend memakai layanan BaaS. | Flutter dan Supabase. Penggunaan Gemini free tier mengikuti kuota project Google. |

## 3. Fitur dan status

Legenda status: ✅ Tersedia (sudah diimplementasikan di kode), 🟡 Terbatas (ada syarat atau belum diuji penuh), dan ⏳ Belum (belum diimplementasikan).

| Fitur | Fungsi | Status |
| --- | --- | --- |
| 🔐 Sign Up dan Sign In | Daftar dan masuk dengan email dan kata sandi lewat Supabase Auth. Sesi dipulihkan saat aplikasi dibuka kembali, dan pengguna dapat keluar. | ✅ Tersedia |
| 🔵 Masuk dengan Google | Tombol Masuk dan Daftar dengan Google sudah terhubung ke Supabase Auth. Butuh konfigurasi Google Cloud dan Supabase, dan hanya akun penguji yang dapat masuk selama consent screen berstatus Testing. Pengujian sampai Beranda belum didokumentasikan. | 🟡 Terbatas |
| 🔑 Lupa kata sandi (OTP) | Ada di desain Figma. | ⏳ Belum |
| 🏠 Beranda | Saldo (pemasukan dikurangi pengeluaran), pemasukan dan pengeluaran bulan berjalan, status budget, dan transaksi terakhir. Menu bawah berisi Beranda, Dashboard, Catat, Budget, dan Transaksi. | ✅ Tersedia |
| ✍️ Catat (Manual Logging) | Form jenis transaksi, tanggal, nominal, kategori berkelompok yang dapat dicari, akun pembayaran, lokasi, dan keterangan. Tombol Selesai menyimpan lalu menutup form. Tombol Tambah Lagi menyimpan lalu mengosongkan isian. | ✅ Tersedia |
| 📈 Dashboard | Total pengeluaran, grafik batang enam bulan terakhir, rata-rata enam bulan, dan diagram per kategori. Filter periode: Bulan ini, 3 bulan, 6 bulan, Tahun ini, dan Semua waktu. | ✅ Tersedia |
| 🎯 Budget | Tambah, ubah, dan hapus anggaran per kategori. Periode Setiap Minggu, Setiap Bulan, atau Setiap Tahun. Satu kategori hanya boleh punya satu budget. Kartu menampilkan batas, pemakaian, sisa, dan persentase. | ✅ Tersedia. Peringatan otomatis saat mendekati batas belum ada. |
| 🧾 Transaksi (Histori) | Daftar per hari dari yang terbaru, filter rentang tanggal dan kategori, 30 transaksi per halaman dengan tombol Muat lebih banyak. | ✅ Tersedia. Ubah dan hapus transaksi belum ada. |
| 💬 AI Chat | Percakapan keuangan, balasan cepat, lampiran gambar, dan akses ke Voice Logging. | ✅ Tersedia. Butuh server AI untuk jawaban nyata, dan riwayat tidak disimpan ke database. |
| 🎙️ Voice Logging | Rekam satu transaksi, Gemini membuat transkrip dan draft, pengguna memeriksa lalu menyimpan. | ✅ Tersedia. Butuh server AI dan akun yang sudah masuk. |
| 👪 Grup keluarga | Tabel `family_group` sudah ada di database. | ⏳ Belum (tanpa antarmuka) |

## 4. Arsitektur

Aplikasi Flutter berbicara dengan dua layanan. Data keuangan dan autentikasi langsung ke Supabase. Fitur AI lewat server Node.js, supaya kunci Gemini tidak pernah masuk ke aplikasi.

```mermaid
flowchart LR
    U["👤 Pengguna"] --> A["📱 Aplikasi Flutter<br/>Android, iOS, web"]
    A -->|"Auth + Data API (RLS)"| S[("🗄️ Supabase<br/>Auth + PostgreSQL")]
    A -->|"HTTP /api/chat dan /api/voice"| N["⚙️ Server Node.js<br/>folder server/"]
    N -->|"token sesi pengguna"| S
    N --> G["✨ Gemini API"]

    classDef user fill:#FEF3C7,stroke:#F59E0B,color:#78350F
    classDef app fill:#DBEAFE,stroke:#2563EB,color:#1E3A8A
    classDef db fill:#DCFCE7,stroke:#16A34A,color:#14532D
    classDef srv fill:#EDE9FE,stroke:#7C3AED,color:#4C1D95
    class U user
    class A app
    class S db
    class N,G srv
```

Struktur kode Flutter dikelompokkan per fitur di `lib/features/`. Setiap fitur umumnya terdiri atas tiga lapisan:

| Lapisan | Isi |
| --- | --- |
| `presentation` | Halaman, widget, dan controller (`ChangeNotifier`). |
| `domain` | Model dan aturan, misalnya perhitungan periode dan filter. |
| `data` | Kontrak repository dan implementasi akses Supabase. |

Beberapa keputusan desain yang perlu diketahui pembaca kode:

- Repository dipakai sebagai kontrak. Karena itu aplikasi dapat berjalan dengan data demo di memori tanpa Supabase, dan lebih mudah diuji.
- Aplikasi tidak memakai package state management tambahan. Setelah transaksi tersimpan, penanda revisi transaksi (`_transactionRevision`) memicu Dashboard, Budget, dan Histori memuat ulang.
- Nominal dihitung dalam satuan sen (perseratus Rupiah) pada Dashboard dan Budget, supaya penjumlahan tidak terkena galat pembulatan desimal.
- Server AI tidak memakai service-role key. Server hanya menerima token sesi pengguna, sehingga RLS tetap berlaku.

## 5. Teknologi

| Komponen | Teknologi | Fungsi |
| --- | --- | --- |
| 📱 Aplikasi | Flutter 3.47 atau lebih baru, Dart `^3.13.0`, `material_ui`, font Poppins | Antarmuka lintas platform. |
| 🗄️ Backend as a Service | Supabase (`supabase_flutter` 2.18.3): Auth, PostgreSQL, Data API, RLS | Akun, penyimpanan data, dan kontrol akses per akun. |
| 📊 Grafik dan format | `fl_chart` 1.3.1, `intl` 0.20.3 | Grafik pengeluaran, serta format Rupiah dan tanggal Indonesia. |
| 💬 AI Chat | `http`, `image_picker`, `file_selector` | Permintaan ke server AI dan lampiran gambar. |
| 🎙️ Voice Logging | `record`, `audioplayers` | Merekam dan memutar ulang suara. |
| ⚙️ Server AI | Node.js 22 atau lebih baru, tanpa framework, model `gemini-flash-lite-latest` | Pemeriksaan topik, jawaban, dan ekstraksi transaksi dari suara. |
| 🧪 Pengujian | `flutter test`, `node --test`, pgTAP (`supabase test db`) | Tes unit, widget, backend, dan kebijakan RLS. |

## 6. Menjalankan aplikasi

### Prasyarat

- [Flutter SDK](https://docs.flutter.dev/get-started/install) sudah terpasang, minimal 3.47.0 dengan Dart sesuai batas `^3.13.0` di `pubspec.yaml`.
- Perangkat, emulator, atau browser yang mendukung Flutter.

```bash
flutter doctor
```

### Instalasi

```bash
git clone https://github.com/fuhrerhn/SiFinance.git sifinance
cd sifinance
flutter pub get
```

### Pilih mode

```mermaid
flowchart TD
    Mulai(["▶️ Mulai"]) --> Q1{"Punya berkas<br/>config/supabase.json?"}
    Q1 -->|Tidak| D["🟢 Mode A: demo<br/>flutter run -d chrome"]
    Q1 -->|Ya| B["🔵 Mode B: Supabase<br/>--dart-define-from-file"]
    B --> Q2{"Perlu AI Chat atau<br/>Voice Logging?"}
    Q2 -->|Ya| C["🟣 Mode C: jalankan server/<br/>lalu tambahkan API_BASE_URL"]
    Q2 -->|Tidak| Selesai(["✅ Siap dipakai"])
    C --> Selesai
    D --> Selesai

    classDef a fill:#DCFCE7,stroke:#16A34A,color:#14532D
    classDef b fill:#DBEAFE,stroke:#2563EB,color:#1E3A8A
    classDef c fill:#EDE9FE,stroke:#7C3AED,color:#4C1D95
    class D a
    class B b
    class C c
```

| Mode | Kapan dipakai | Butuh konfigurasi |
| --- | --- | --- |
| 🟢 A. Demo | Melihat tampilan dan alur dengan cepat. | Tidak ada. |
| 🔵 B. Supabase | Memakai akun dan data sungguhan. | `config/supabase.json`. |
| 🟣 C. AI dan Voice | Mencoba AI Chat dan Voice Logging dengan model nyata. | `server/.env` dan `config/supabase.json`. |

### 🟢 Mode A: demo, tanpa konfigurasi

```bash
flutter run -d chrome
```

Alurnya dimulai dari splash dan onboarding, lalu formulir demo dan Beranda. Formulir demo menyimulasikan masuk dan pendaftaran. Data yang dibuat selama sesi demo tersimpan di memori dan dapat dilihat di Dashboard, Budget, dan Transaksi.

> [!WARNING]
> Transaksi mode demo tidak dikirim ke Supabase dan hilang saat pengguna keluar atau memuat ulang aplikasi. Beranda menampilkan pemberitahuan mode demo agar data tidak disangka tersimpan di server.

Cara masuk pada mode ini dijelaskan di [bagian 7](#7-tutorial-login).

### 🔵 Mode B: Supabase

1. Siapkan backend. Ada dua pilihan:
   - Proyek hosted: minta URL proyek dan publishable key kepada tim.
   - Backend lokal: pasang Supabase CLI, jalankan Docker, lalu jalankan `supabase start` dari root proyek. CLI menerapkan migrasi dan memuat data demo lokal.
2. Salin `config/supabase.example.json` menjadi `config/supabase.json`, lalu isi `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` dari proyek hosted atau dari keluaran `supabase status`.
3. Jalankan Flutter dengan berkas konfigurasi tersebut.

```bash
flutter run -d chrome --web-port 5173 --dart-define-from-file=config/supabase.json
```

> [!IMPORTANT]
> Berkas `config/supabase.example.json` berisi `http://127.0.0.1:54321`, yaitu alamat Supabase lokal. Jika Anda memakai proyek hosted, ganti nilainya. Kalau tidak, aplikasi mencari Supabase di komputer Anda sendiri dan koneksi akan ditolak. Berkas `config/supabase.json` juga masuk `.gitignore`, jadi tidak ikut di repositori dan harus diminta terpisah dari tim.

Tanpa `--dart-define-from-file=config/supabase.json`, aplikasi berjalan dalam mode demo walaupun berkas konfigurasi ada.

Setelah masuk, Dashboard, Catat, Budget, dan Transaksi memakai data Supabase milik akun tersebut. Pemakaian budget dihitung dari pengeluaran kategori yang sama pada rentang tanggal periode budget. Dashboard menampilkan enam bulan kalender terakhir, dan filter periode mengubah total serta pembagian kategori.

Catatan platform:

- Android Emulator dengan Supabase lokal memakai `http://10.0.2.2:54321`.
- Konfigurasi Android memakai NDK `30.0.16248370` dan `kotlin.incremental=false` untuk mengatasi cache Kotlin lintas drive Windows.
- Untuk Supabase hosted, terapkan seluruh migrasi ke proyek tujuan dan pastikan Data API mengekspos skema `public`. Data demo ditambahkan terpisah dari migrasi.

### 🟣 Mode C: AI Chat dan Voice Logging

Lihat [bagian 9](#9-ai-chat-dan-voice-logging).

## 7. Tutorial login

### 7.1 Mode demo

Mode ini tidak memanggil Supabase, jadi tidak ada akun sungguhan.

1. Jalankan `flutter run -d chrome` (tanpa `--dart-define-from-file`).
2. Lewati splash dan onboarding dengan tombol Lanjut.
3. Di halaman Sign In, isi email apa saja yang berakhiran `@gmail.com`, misalnya `penilai@gmail.com`. Emailnya tidak dikirim ke mana pun.
4. Isi kata sandi minimal 6 karakter, lalu tekan masuk.

> [!NOTE]
> Pada mode demo, tombol Masuk dengan Google hanya membuka Beranda demo dan tidak menjalankan login Google.

### 7.2 Mode Supabase dengan email dan kata sandi

1. Pastikan `config/supabase.json` berisi URL dan publishable key proyek hosted, lalu jalankan aplikasi dengan perintah di Mode B.
2. Di halaman Sign In, masuk dengan akun yang terdaftar di proyek tersebut. Gunakan akun uji dari tim.
3. Atau pilih Daftar di bagian bawah, isi nama, email, kata sandi (minimal 6 karakter), dan konfirmasi kata sandi. Pendaftaran di proyek hosted mengikuti pengaturan konfirmasi email proyek. Jika konfirmasi email aktif, aplikasi menampilkan pesan untuk memeriksa email.
4. Setelah berhasil, aplikasi membuka Beranda. Jika browser masih menyimpan sesi untuk alamat yang sama, aplikasi langsung membuka Beranda tanpa melewati splash dan onboarding. Tombol keluar ada di Beranda.

Pada backend lokal dari `supabase start`, seed menyediakan dua akun, `demo-a@example.com` dan `demo-b@example.com`, dengan kata sandi `SiFinanceDemo123!`. Total pengeluaran bulan berjalan keduanya adalah Rp1.250.000 dan Rp875.000.

### 7.3 Masuk dengan Google

Alurnya: aplikasi memanggil `AuthRepository.signInWithGoogle()`, browser membuka halaman login Google lewat Supabase Auth, lalu pengguna kembali ke aplikasi. Alamat kembalinya adalah alamat asal aplikasi di web, atau `com.example.tekber://login-callback/` di Android.

```mermaid
sequenceDiagram
    actor P as Pengguna
    participant A as Aplikasi Flutter
    participant S as Supabase Auth
    participant G as Google
    P->>A: Tekan Masuk dengan Google
    A->>S: signInWithOAuth (google, redirectTo)
    S->>G: Arahkan ke halaman login Google
    G-->>P: Pilih akun dan setujui
    G->>S: Callback ke /auth/v1/callback
    S-->>A: Kembali ke alamat aplikasi dengan sesi
    A-->>P: Buka Beranda
```

> [!WARNING]
> Alur ini hanya berjalan jika semua syarat di tabel berikut terpenuhi. Pengujian sampai Beranda belum didokumentasikan pada revisi ini.

| Syarat | Keterangan |
| --- | --- |
| Mode Supabase hosted | Mode demo tidak menjalankan login Google. |
| OAuth client di Google Cloud | Tipe Web application, dengan redirect URI `https://<project-ref>.supabase.co/auth/v1/callback`. |
| Provider Google di Supabase | Aktif, dengan Client ID dan Client Secret dari OAuth client yang sama. |
| Redirect URLs di Supabase | Memuat alamat tempat aplikasi berjalan, misalnya `http://localhost:5173`, dan `com.example.tekber://login-callback/` untuk Android. |
| Akun penguji | Selama consent screen berstatus Testing, hanya email yang terdaftar di Test users yang dapat masuk. |

Karena syarat terakhir, login Google tidak cocok untuk pengujian umum. Penilai disarankan memakai mode demo atau akun email dari tim. Untuk mencoba login Google, minta tim menambahkan email Anda sebagai penguji.

### 7.4 Pemecahan masalah login

<details>
<summary>Klik untuk melihat gejala, penyebab, dan penanganan</summary>

| Gejala | Kemungkinan penyebab | Penanganan |
| --- | --- | --- |
| `127.0.0.1 refused to connect` atau `ERR_CONNECTION_REFUSED` saat login | `config/supabase.json` masih berisi URL contoh lokal, dan Supabase lokal tidak berjalan. | Isi dengan URL proyek hosted, atau jalankan `supabase start`. |
| Tombol Google tidak menampilkan apa pun atau langsung ke Beranda | Aplikasi berjalan dalam mode demo. | Jalankan dengan `--dart-define-from-file=config/supabase.json`. |
| Google menampilkan `Error 401: deleted_client` | OAuth client yang dikonfigurasi di Supabase sudah dihapus di Google Cloud. | Ganti Client ID dan Client Secret di Supabase dengan milik client yang masih aktif. |
| Google menampilkan akses diblokir atau `access_denied` | Email belum terdaftar di Test users. | Tambahkan email ke Test users di consent screen. |
| Setelah memilih akun Google, aplikasi tidak terbuka | Alamat kembali belum ada di Redirect URLs Supabase. | Tambahkan alamat aplikasi, misalnya `http://localhost:5173`. |
| "Email harus berisi @gmail.com" | Mode demo hanya menerima email berakhiran `@gmail.com`. | Pakai email dengan akhiran tersebut. |
| Kata sandi ditolak pada mode demo | Kata sandi kurang dari 6 karakter. | Pakai minimal 6 karakter. |
| Login email gagal di proyek hosted | Proyek Supabase ter-pause karena lama tidak dipakai, atau akun belum terkonfirmasi. | Aktifkan kembali proyek di dashboard Supabase, atau konfirmasi email. |

</details>

## 8. Database dan Supabase

Skema PostgreSQL dibangun dari migrasi di `supabase/migrations/`. Row Level Security membatasi profil, transaksi, dan anggaran pada pemiliknya. Tabel `kategori` dapat dibaca pengguna terautentikasi mana pun karena merupakan data referensi.

```mermaid
erDiagram
    AKUN ||--o{ TRANSAKSI : memiliki
    AKUN ||--o{ BUDGET : menetapkan
    KATEGORI ||--o{ TRANSAKSI : mengelompokkan
    KATEGORI ||--o{ BUDGET : membatasi
    AKUN ||--o{ SESI_AI_CHATBOT : membuka
    SESI_AI_CHATBOT ||--o{ CHAT : berisi
    FAMILY_GROUP |o--o{ AKUN : anggota
```

<details>
<summary>Pemetaan skema ke CDR (klik untuk membuka)</summary>

| Entitas CDR | Implementasi PostgreSQL |
| --- | --- |
| `akun` | `id` UUID merujuk ke Supabase Auth, `full_name` untuk nama, `family_group_id` opsional, dan tiga pengaturan privasi boolean. Email, kata sandi, dan kode verifikasi dikelola Supabase Auth. |
| `transaksi` | `user_id` dan `category_id` sebagai FK, `amount` sebagai `numeric(14,2)`, `transaction_date` sebagai `date`, serta tipe, keterangan, lokasi, akun pembayaran, dan `transaksi_pribadi`. |
| `kategori` | `name` dan `group_name` bertipe `text`, dengan ID `bigint` dan metadata tampilan. |
| `budget` | FK ke akun dan kategori, `limit_amount` bertipe `numeric(14,2)`, tipe periode, dan tanggal awal dan akhir. Field API `total_terpakai` dihitung dari pengeluaran pada periode anggaran. Di SQL, gunakan `public.total_terpakai(b)` dengan `b` sebagai baris anggaran. |
| `family_group` | ID `bigint`, `kode_qr`, dan `tautan_undangan`. |
| `sesi_ai_chatbot` | `sesi_id` dan `akun_id` bertipe UUID, serta `waktu_mulai` bertipe `timestamptz`. |
| `chat` | ID dan FK sesi bertipe UUID, `waktu_kirim` bertipe `timestamptz`, serta `pesan`, `lampiran` opsional, dan `pengirim`. |

</details>

Migrasi `20261129120000_kategori_sesuai_figma.sql` menyelaraskan kategori aktif pengeluaran dengan desain Manual Logging. Belanja, Hiburan, dan Kesehatan dinonaktifkan dengan tetap mempertahankan referensi transaksi dan anggaran lama.

Seed lokal mengisi dua akun, sembilan transaksi, dua anggaran, satu grup keluarga, dua sesi AI, dan tiga pesan. Tabel `sesi_ai_chatbot` dan `chat` sudah tersedia, tetapi AI Chat belum menyimpan percakapan ke sana. Percakapan hanya tersimpan selama halaman terbuka.

Setelah migrasi skema berubah, buat ulang tipe Dart dari database lokal. Generator ini memakai `psql` dan Python 3, karena generator Supabase resmi membutuhkan pustaka Supabase Flutter v3.

```bash
python3 scripts/generate_supabase_types.py postgresql://postgres:postgres@127.0.0.1:54322/postgres
```

## 9. AI Chat dan Voice Logging

### AI Chat

Tampilan meliputi sapaan, empat balasan cepat, bubble pesan, avatar, waktu pesan, menu lampiran, preview gambar, retry, dan reset percakapan. Buka lewat tombol chat mengambang (`ChatFab`) di Beranda dan form Catat, atau lewat tombol Catat Menggunakan AI di form Catat. Pada form, tombol mengambang hanya tampil bila callback AI tersedia dan papan ketik tertutup. Kode halaman ada di `lib/features/chat/`.

Mode demo menampilkan balasan contoh saat `API_BASE_URL` kosong. Untuk membuka AI Chat saja:

```bash
flutter run -d chrome --dart-define=CHAT_ONLY=true
```

Untuk memakai model AI, gunakan Node.js 22 atau lebih baru dan buat API key di Google AI Studio. Salin templat konfigurasi, lalu isi `GEMINI_API_KEY` di `server/.env`.

```bash
cp server/.env.example server/.env
```

Jalankan server dari direktori `server/`.

```bash
cd server
npm start
```

Jalankan Flutter dari root proyek di terminal lain.

```bash
flutter run -d chrome --web-port 5173 --dart-define=CHAT_ONLY=true --dart-define=API_BASE_URL=http://localhost:8080
```

Android Emulator memakai `--dart-define=API_BASE_URL=http://10.0.2.2:8080`. HTTP lokal diizinkan pada build debug Android.

<details>
<summary>Cara kerja server AI (klik untuk membuka)</summary>

- Server menyediakan `POST /api/chat`, `POST /api/voice`, dan `GET /health`. Server menerima JSON hingga 6 MB, memeriksa origin, dan membatasi 20 permintaan per menit serta dua permintaan aktif per alamat IP.
- Satu percakapan yang lolos memerlukan tiga panggilan model: pemeriksaan topik atas pertanyaan, pembuatan jawaban berbahasa Indonesia (maksimal 180 kata, dengan konteks produk dari `server/context.md`), lalu pemeriksaan independen atas jawaban. Respons pemeriksaan yang tidak valid menghasilkan penolakan tetap.
- Model bawaan adalah `gemini-flash-lite-latest` dan dapat diganti lewat `GEMINI_MODEL`. Free tier mengikuti kuota project Google. API key hanya ada di server.
- Jika pengguna sudah masuk, aplikasi mengirim token sesi Supabase. Server memeriksa token itu ke Supabase Auth, lalu membaca `transaksi` enam bulan kalender terakhir dan `budget` aktif dengan token yang sama. RLS membatasi baris ke pemilik akun, dan server juga memfilter `user_id` hasil verifikasi. Server tidak memakai service-role key dan tidak menerima `user_id` dari aplikasi, sehingga AI hanya menerima ringkasan data milik akun tersebut. Server harus memiliki `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` di `server/.env`.
- Tanpa sesi, misalnya pada mode `CHAT_ONLY`, AI Chat berjalan tanpa data akun.
- Gambar yang didukung adalah JPG, PNG, dan WebP, maksimal 4 MB. Riwayat yang dikirim pada pertanyaan lanjutan berisi teks (maksimal 12 pesan terakhir), jadi lampirkan kembali gambar untuk analisis ulang.

</details>

> [!NOTE]
> Perilaku model nyata perlu diuji dengan API key aktif, dan pemeriksaan topik bersifat probabilistik.

### Voice Logging

Isi `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` di `server/.env` dengan nilai dari proyek yang sama dengan Flutter, lalu jalankan server dengan `npm start` dari direktori `server`. Jalankan aplikasi lengkap agar pengguna dapat masuk dengan akun Supabase.

```bash
flutter run -d chrome --web-port 5173 --dart-define-from-file=config/supabase.json --dart-define=API_BASE_URL=http://localhost:8080
```

```mermaid
flowchart LR
    R["🎙️ Rekam satu transaksi"] --> P["Proses suara dengan Gemini"]
    P --> T["📝 Transkrip dan draft transaksi"]
    T --> C{"Pengguna memeriksa"}
    C -->|Simpan transaksi| DB[("🗄️ Tabel transaksi")]
    C -->|Batal| X["Draft dibuang"]

    classDef step fill:#EDE9FE,stroke:#7C3AED,color:#4C1D95
    classDef ok fill:#DCFCE7,stroke:#16A34A,color:#14532D
    class R,P,T step
    class DB ok
```

Dari AI Chat, ketuk ikon mikrofon, rekam satu transaksi, lalu pilih Proses suara dengan Gemini. Gemini menerima audio dan mengembalikan transkrip serta rincian transaksi. Periksa hasilnya sebelum memilih Simpan transaksi. Misalnya, ucapan "I just bought naspad 10k" menjadi pengeluaran Rp10.000 untuk kategori Makanan.

Server tidak menyimpan transaksi secara otomatis. Transaksi disimpan sebagai transaksi pribadi milik akun yang sedang masuk setelah pengguna menyetujui draft. PostgreSQL mengisi `created_at` dan `updated_at`. Tanggal transaksi memakai tanggal yang diucapkan, atau hari ini bila tidak disebut. Rekaman sementara dihapus saat layar ditutup. Mikrofon web memerlukan localhost atau HTTPS.

## 10. Pengujian

Jalankan pemeriksaan kode dan tes Flutter dari root proyek.

```bash
flutter analyze
flutter test
```

Tes server dijalankan dari direktori `server/`.

```bash
cd server
npm test
```

Tes yang membutuhkan stack Supabase lokal aktif:

```bash
supabase db lint --schema public,private --fail-on warning
supabase test db
flutter test test/supabase_integration_test.dart \
  --dart-define-from-file=config/supabase.json \
  --dart-define=RUN_SUPABASE_INTEGRATION=true
```

> [!CAUTION]
> Jalankan skenario integrasi dengan konfigurasi lokal. Tes registrasi menambah akun pada proyek yang dituju, jadi jangan diarahkan ke proyek hosted.

| Lapisan | Cakupan |
| --- | --- |
| Unit dan widget Flutter (`test/`) | Login dan registrasi (termasuk tombol Google), onboarding, navigasi dan ringkasan Beranda, pencatatan manual, Histori, Dashboard, AI Chat, dan voice logging. |
| Integrasi Supabase lokal | Login dua akun demo, pembacaan data per akun, pembatasan lintas akun, registrasi, pemulihan sesi, dan keluar. |
| Kebijakan database (`supabase/tests/`) | Pengujian pgTAP untuk akses tanpa sesi, akses pemilik, dan pembatasan lintas akun. |
| Server (`server/*.test.mjs`) | Penolakan topik di luar lingkup, validasi payload dan lampiran, galat API key dan kuota, CORS dan pembatasan laju, endpoint voice, dan akses data akun dengan token sesi. |

## 11. Struktur proyek

```text
sifinance/
├── assets/            # Font, ikon, logo, dan ilustrasi
├── config/            # Templat konfigurasi Supabase (supabase.json tidak ikut Git)
├── lib/
│   ├── main.dart      # Titik masuk aplikasi
│   ├── app.dart       # Tema, rute, dan pemilihan layar awal
│   ├── core/          # Navigasi (AppShell) dan klien Supabase
│   └── features/      # auth, onboarding, splash, home, manual_logging,
│                      # histori_transaksi, dashboard, budget, chat, voice_logging
├── scripts/           # Generator tipe Dart dari database
├── server/            # API AI Chat dan Voice Logging, serta tes Node.js
├── supabase/          # Konfigurasi, migrasi, seed, dan tes SQL
├── test/              # Tes Flutter
├── CONTRIBUTING.md    # Panduan membaca kode dan berkontribusi
└── pubspec.yaml       # Dependensi dan metadata proyek
```

Konfigurasi target tersedia di `android/`, `ios/`, `web/`, `linux/`, `macos/`, dan `windows/`.

## 12. Keterbatasan dan rencana pengembangan

| Keterbatasan saat ini | Rencana |
| --- | --- |
| Riwayat percakapan AI Chat belum disimpan ke database, padahal tabelnya sudah tersedia. | Menyimpan riwayat ke database dengan tetap dibatasi RLS. |
| Ubah dan hapus transaksi dari Histori belum tersedia. | Menambahkan fitur ubah dan hapus transaksi. |
| Peringatan otomatis saat pengeluaran mendekati batas budget belum ada. Indikator yang ada berupa kartu budget. | Menambahkan peringatan anggaran otomatis. |
| Pemulihan kata sandi dengan OTP belum diimplementasikan. | Menyelesaikan pemulihan kata sandi dengan OTP. |
| Login Google bergantung pada konfigurasi Google Cloud dan Supabase, dan belum diuji penuh sampai Beranda. | Menguji alur lengkap dan mendokumentasikan hasilnya. |
| Antarmuka grup keluarga dan pengaturan privasi belum dibuat. | Menambahkan Family Group dan pengaturan privasi. |
| Pesan galat `startupError` saat Supabase gagal dimulai belum ditampilkan di layar. | Menampilkan pesan galat tersebut. |
| Tidak ada integrasi dengan rekening bank atau dompet digital. | Belum direncanakan. |

## 13. Dokumentasi dan tautan

| | Tautan |
| --- | --- |
| 🤝 | [Panduan kontribusi](CONTRIBUTING.md) |
| 🎨 | [Website SiFinance (Framer)](https://sifinance.framer.website/) |
| 🖌️ | [Figma](https://www.figma.com/design/i80Wqb7FH7h5xENDJIqadd/Workspace?node-id=651-11523) |
| 📄 | [Proposal SiFinance](https://docs.google.com/document/d/1TwlXNP-6PDe-9W5qGp9p6KpwvoDlnpAWJMJwtfQgt64/edit?usp=sharing) |
| 📘 | [Final Report](https://drive.google.com/file/d/1pF_tffor4AOPkYp6tAFZOXg8ML9j8Nlf/view) |
| 📒 | [Logbook](https://docs.google.com/spreadsheets/d/1j2anqDvT69hO2wmlaCmWk45P5Fl-iSF7MAmQIiyRJ2k/edit?gid=179656092#gid=179656092) |
