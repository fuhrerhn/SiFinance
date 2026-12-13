# SiFinance
> **Spend wise. life nice.**

SiFinance adalah aplikasi pengelolaan keuangan pribadi dan keluarga yang dikembangkan menggunakan **Flutter**. Aplikasi ini bertujuan mempermudah pencatatan transaksi, pengaturan anggaran, dan pemantauan arus kas sehari-hari dalam satu tempat.

Repositori ini berisi pengembangan aplikasi Flutter berdasarkan [prototipe desain SiFinance](https://sifinance.framer.website/).

## Fitur

| Menu | Implementasi |
| --- | --- |
| **Beranda** | Ringkasan sisa keuangan, pemasukan/pengeluaran bulan berjalan, budget, dan transaksi terakhir dari repository yang sama dengan Dashboard, Budget, dan Transaksi. Setelah transaksi disimpan lewat **Catat**, Beranda langsung memuat ulang. Mode Supabase juga menyediakan akses cepat ke Dashboard Personal dan Budget. |
| **Dashboard** | Total pengeluaran, tren dan rata-rata enam bulan, pembagian per kategori, dan filter periode. |
| **Catat** | Formulir pemasukan dan pengeluaran. Penyimpanan memuat ulang Beranda, Dashboard, Budget, dan Histori Transaksi yang sudah dibuka. |
| **Budget** | Tambah dan edit anggaran bulanan per kategori. Kartu menampilkan batas, pemakaian, sisa, dan persentase. |
| **Transaksi** | Histori pemasukan dan pengeluaran, dikelompokkan per hari, dengan filter rentang tanggal dan kategori. |
| **AI Chat** | Percakapan keuangan, pertanyaan cepat, lampiran gambar, dan akses **Voice Logging**. Buka lewat tombol chat mengambang (`ChatFab`) di Beranda dan form Catat, atau **Catat → Catat Menggunakan AI**. Saat pengguna masuk, AI membaca transaksi dan budget milik akun itu saja. Memakai respons demo jika server AI belum dikonfigurasi. |

## Teknologi

- **Flutter** = Framework untuk pengembangan aplikasi lintas platform.
- **Dart** = Bahasa pemrograman yang digunakan.
- **Supabase** = Autentikasi email/password, penyimpanan data, dan kontrol akses per akun.

AI Chat menggunakan HTTP, flutter_svg, image_picker, dan file_selector. Backend Node.js menghubungkan model Gemini dengan pemeriksaan topik khusus SiFinance dan keuangan.

## Memulai
### Prasyarat
- [Flutter SDK](https://docs.flutter.dev/get-started/install) sudah terpasang dan dikonfigurasi.
- Flutter minimal 3.47.0 dengan Dart sesuai batas `^3.13.0` di `pubspec.yaml`.
- Perangkat, emulator, atau browser yang mendukung Flutter.

Periksa lingkungan pengembangan:
```bash
flutter doctor
```

### Instalasi
```bash
git clone https://github.com/fuhrerhn/SiFinance.git sifinance
cd sifinance
flutter pub get
```


### Mode demo di browser

```bash
flutter run -d web-server
```

Buka alamat yang dicetak Flutter. Alurnya dimulai dari splash dan onboarding, lalu formulir demo dan Beranda. Formulir demo menyimulasikan masuk dan pendaftaran. Data keuangan yang dibuat selama sesi demo tersimpan dalam memori dan dapat dilihat di Dashboard, Budget, dan Transaksi. **Transaksi mode demo tidak dikirim ke Supabase** dan hilang saat pengguna keluar atau memuat ulang aplikasi. Beranda menampilkan pemberitahuan mode demo agar data tidak disangka tersimpan ke server.

### Mode Supabase di browser

1. Untuk backend lokal, pasang Supabase CLI, jalankan Docker, lalu jalankan `supabase start` dari root proyek. CLI menerapkan migrasi dan memuat data demo lokal.
2. Salin `config/supabase.example.json` ke `config/supabase.json`. Isi `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` dari proyek hosted atau keluaran `supabase status` untuk lingkungan lokal.
3. Jalankan Flutter dan buka `http://127.0.0.1:5173/`.

```bash
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 5173 --dart-define-from-file=config/supabase.json
```

Tanpa `--dart-define-from-file=config/supabase.json`, aplikasi berjalan dalam mode demo walaupun berkas konfigurasi tersedia. Dalam mode itu, tabel `transaksi` di Supabase tidak akan bertambah.

Setelah splash dan onboarding, pilih **Masuk** atau **Daftar** jika sesi belum tersedia. Jika browser masih menyimpan sesi Supabase untuk origin tersebut, tombol **Lanjut** langsung membuka Beranda. Gunakan tombol keluar di Beranda untuk mengakhiri sesi. Pendaftaran hosted mengikuti pengaturan konfirmasi email proyek. Autentikasi yang terintegrasi menggunakan email dan kata sandi.

Dashboard, Catat, Budget, dan Transaksi menggunakan data Supabase milik akun yang masuk. Di **Budget**, gunakan tombol **Tambah** untuk memilih kategori, menetapkan batas, dan memilih periode **Setiap Bulan**. Pemakaian dihitung dari pengeluaran kategori tersebut pada bulan berjalan. Grafik Dashboard menampilkan enam bulan kalender terakhir, sedangkan filter mengubah total dan pembagian kategori. Di **Transaksi**, pengguna dapat menarik daftar untuk memuat ulang atau memilih **Muat lebih banyak** untuk melihat halaman berikutnya.

Untuk Android Emulator dengan Supabase lokal, gunakan URL `http://10.0.2.2:54321`. Pada seed lokal, akun `demo-a@example.com` dan `demo-b@example.com` memakai kata sandi `SiFinanceDemo123!`. Total pengeluaran bulan berjalan masing-masing Rp1.250.000 dan Rp875.000.

Untuk Supabase hosted, terapkan seluruh migrasi ke proyek tujuan dan pastikan Data API mengekspos skema `public`. Gunakan URL HTTPS dan publishable key proyek pada konfigurasi Flutter. Tambahkan data demo secara terpisah dari migrasi jika proyek memang dipakai untuk pengembangan.

#### Pemetaan skema ke CDR

| Entitas CDR | Implementasi PostgreSQL |
| --- | --- |
| `akun` | `id` UUID merujuk ke Supabase Auth, `full_name` untuk nama, `family_group_id` opsional, dan tiga pengaturan privasi boolean. Email, kata sandi, dan kode verifikasi dikelola Supabase Auth. |
| `transaksi` | `user_id` dan `category_id` sebagai FK, `amount` sebagai `numeric(14,2)`, `transaction_date` sebagai `date`, serta tipe, keterangan, lokasi, akun pembayaran, dan `transaksi_pribadi`. |
| `kategori` | `name` dan `group_name` bertipe `text`, dengan ID `bigint` dan metadata tampilan. |
| `budget` | FK ke akun dan kategori, `limit_amount` bertipe `numeric(14,2)`, tipe periode, dan tanggal awal/akhir. Field API `total_terpakai` dihitung dari pengeluaran pada periode anggaran. Di SQL, gunakan `public.total_terpakai(b)` dengan `b` sebagai baris anggaran. |
| `family_group` | ID `bigint`, `kode_qr`, dan `tautan_undangan`. |
| `sesi_ai_chatbot` | `sesi_id` dan `akun_id` bertipe UUID, serta `waktu_mulai` bertipe `timestamptz`. |
| `chat` | ID dan FK sesi bertipe UUID, `waktu_kirim` bertipe `timestamptz`, serta `pesan`, `lampiran` opsional, dan `pengirim`. |

Migrasi `20261129120000_kategori_sesuai_figma.sql` menyelaraskan kategori aktif pengeluaran dengan desain Manual Logging. Belanja, Hiburan, dan Kesehatan dinonaktifkan dengan tetap mempertahankan referensi transaksi dan anggaran lama.

Seed lokal mengisi dua akun, sembilan transaksi, dua anggaran, satu grup keluarga, dua sesi AI, dan tiga pesan. Akses transaksi dibatasi pada pemilik akun. Halaman AI Chat menyimpan percakapan dalam memori selama halaman terbuka.

Jalankan verifikasi berikut saat stack lokal aktif.

```bash
flutter analyze
flutter test
supabase db lint --schema public,private --fail-on warning
supabase test db
flutter test test/supabase_integration_test.dart \
  --dart-define-from-file=config/supabase.json \
  --dart-define=RUN_SUPABASE_INTEGRATION=true
```

Setelah migrasi skema berubah, buat ulang tipe Dart dari database lokal. Generator ini memakai `psql` dan Python 3 karena generator Supabase resmi membutuhkan pustaka Supabase Flutter v3.

```bash
python3 scripts/generate_supabase_types.py postgresql://postgres:postgres@127.0.0.1:54322/postgres
```

### AI Chat
Tampilan meliputi sapaan, empat balasan cepat, bubble pesan, avatar, waktu pesan, menu lampiran, preview gambar, retry, dan reset percakapan. Font Poppins dan aset Figma disimpan di `assets/`. Kode halaman tersedia di `lib/features/chat/`.
Buka lewat tombol chat mengambang di Beranda dan form **Catat** (pada form, tombol hanya tampil bila callback AI tersedia dan papan ketik tertutup), atau **Catat → Catat Menggunakan AI**. Tombol kembali membawa pengguna ke formulir yang sedang diisi. Untuk membuka AI Chat saja, gunakan mode pengembangan berikut. Mode demo menampilkan balasan contoh saat `API_BASE_URL` kosong.
```bash
flutter run -d chrome --dart-define=CHAT_ONLY=true
```

Untuk memakai model AI, gunakan Node.js 22+, buat API key pada Google AI Studio, lalu salin konfigurasi berikut dan isi `GEMINI_API_KEY` di `server/.env`.
```bash
cp server/.env.example server/.env
```

Setelah mengisi kunci, jalankan server dari direktori `server/`.

```bash
cd server
npm start
```

Jalankan Flutter dari root proyek pada terminal lain.

```bash
flutter run -d chrome --web-port 5173 --dart-define=CHAT_ONLY=true --dart-define=API_BASE_URL=http://localhost:8080
```

Android Emulator menggunakan `--dart-define=API_BASE_URL=http://10.0.2.2:8080`. HTTP lokal diizinkan pada build debug Android. Konfigurasi Android menggunakan NDK `30.0.16248370` dan `kotlin.incremental=false` untuk mengatasi cache Kotlin lintas drive Windows.

Backend memakai `gemini-flash-lite-latest` dan free tier mengikuti kuota project Google. Nama model dapat diatur melalui `GEMINI_MODEL`. API key disimpan di server. Pemeriksaan topik dilakukan sebelum membuat jawaban dan sekali lagi sebelum jawaban ditampilkan. Respons pemeriksaan yang tidak valid menghasilkan penolakan tetap. Satu percakapan yang lolos memerlukan tiga panggilan model.

Konteks produk dari laporan tersedia pada `server/context.md`.

Jika pengguna sudah masuk, aplikasi mengirim token sesi Supabase ke server. Server memeriksa token itu ke Supabase Auth, lalu membaca `transaksi` enam bulan kalender terakhir dan `budget` aktif dengan token yang sama. RLS membatasi baris ke pemilik akun, dan server juga memfilter `user_id` hasil verifikasi. Server tidak memakai service-role key dan tidak menerima `user_id` dari aplikasi, sehingga AI hanya menerima ringkasan data milik akun tersebut. Ringkasan ini dikirim ke Gemini bersama pertanyaan. Server harus memiliki `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` di `server/.env`. Tanpa sesi, misalnya pada mode `CHAT_ONLY`, AI Chat berjalan tanpa data akun. Pengguna dapat mengirimkan angka dan gambar transaksi untuk analisis. Chat tersimpan selama halaman terbuka. Mode demo menggunakan respons tetap. Perilaku model nyata memerlukan pengujian dengan API key aktif, dan pemeriksaan model bersifat probabilistik.

Gambar yang didukung adalah JPG, PNG, dan WebP dengan ukuran maksimal 4 MB. Ketersediaan kamera mengikuti platform. Riwayat yang dikirim pada pertanyaan lanjutan berisi teks. Lampirkan kembali gambar untuk analisis ulang.

Pemeriksaan kode dan alur chat dapat dijalankan dengan perintah berikut.
```bash
flutter analyze
flutter test
cd server
npm test
```

### Voice Logging

Untuk memproses dan menyimpan rekaman, isi `SUPABASE_URL` dan
`SUPABASE_PUBLISHABLE_KEY` di `server/.env` dengan nilai dari proyek yang juga
dipakai Flutter. Jalankan server dengan `npm start` dari direktori `server`.
Jalankan aplikasi lengkap agar pengguna dapat masuk dengan akun Supabase.

```bash
flutter run -d chrome --web-port 5173 --dart-define-from-file=config/supabase.json --dart-define=API_BASE_URL=http://localhost:8080
```

Dari **AI Chat**, ketuk ikon mikrofon, rekam satu transaksi, lalu pilih
**Proses suara dengan Gemini**. Gemini menerima audio dan mengembalikan
transkrip serta rincian transaksi. Periksa hasilnya sebelum memilih
**Simpan transaksi**. Misalnya, ucapan “I just bought naspad 10k” menjadi
pengeluaran Rp10.000 untuk kategori Makanan.

Transaksi disimpan sebagai transaksi pribadi milik akun yang sedang masuk.
PostgreSQL mengisi `created_at` dan `updated_at`. Tanggal transaksi memakai
tanggal yang diucapkan atau hari ini bila tanggal tidak disebut. Rekaman
sementara dihapus saat layar ditutup. Mikrofon web memerlukan localhost atau HTTPS.

## Struktur Proyek
```text
sifinance/
├── assets/           # Font, ikon, dan ilustrasi
├── config/           # Templat konfigurasi Supabase
├── lib/
│   ├── main.dart     # Titik masuk aplikasi
│   ├── core/         # Navigasi dan klien Supabase
│   └── features/     # Modul aplikasi, termasuk histori dan AI Chat
├── server/           # API AI Chat dan tes Node.js
├── supabase/         # Konfigurasi, migrasi, seed, dan tes SQL
├── test/             # Tes Flutter
└── pubspec.yaml      # Dependensi dan metadata proyek
```
Konfigurasi target tersedia di `android/`, `ios/`, `web/`, `linux/`, `macos/`, dan `windows/`.

## Rencana Pengembangan

- Menambahkan pencatatan melalui perintah suara.
- Menambahkan Family Group dan pengaturan privasi dari antarmuka.
- Menyimpan riwayat percakapan AI Chat ke database.

## Referensi Desain
Pengembangan aplikasi mengacu pada prototipe desain SiFinance.
- [Website SiFinance](https://sifinance.framer.website/)

## Dokumentasi

- [Bab III · Implementasi SIFinance](BAB-3-SIFinance.md)
- Final Report: https://drive.google.com/file/d/1pF_tffor4AOPkYp6tAFZOXg8ML9j8Nlf/view
- Figma: https://www.figma.com/design/i80Wqb7FH7h5xENDJIqadd/Workspace?node-id=651-11523
- Logbook: https://docs.google.com/spreadsheets/d/1j2anqDvT69hO2wmlaCmWk45P5Fl-iSF7MAmQIiyRJ2k/edit?gid=179656092#gid=179656092
- ProposalSifinance: https://docs.google.com/document/d/1TwlXNP-6PDe-9W5qGp9p6KpwvoDlnpAWJMJwtfQgt64/edit?usp=sharing
