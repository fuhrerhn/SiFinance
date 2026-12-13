# Panduan Kontribusi — SiFinance

Selamat datang! Panduan ini untuk kontributor yang **baru pertama kali melihat
codebase SiFinance**: cara menjalankan proyek, cara membaca kode secara
berurutan, di mana setiap fitur tinggal, dan resep praktis untuk mengembangkan
fitur baru tanpa kehilangan arah.

> Aturan main singkat: hormati sesama kontributor, tulis perubahan sekecil
> mungkin yang menyelesaikan satu masalah, jangan pernah meng-commit secret
> (kunci API, `config/supabase.json`, `server/.env`), dan pastikan
> `flutter analyze` + test terkait lulus sebelum membuka pull request.

---

## 1. Gambaran Singkat

SiFinance adalah aplikasi Flutter untuk pencatatan keuangan pribadi/keluarga:
pencatatan transaksi (manual, AI Chat, dan voice logging), dashboard
pengeluaran, smart budgeting per kategori, dan histori transaksi. Datanya
disimpan di **Supabase** (Auth + PostgreSQL + Row Level Security), sedangkan
AI Chat/Voice memakai **server Node.js** terpisah yang memanggil Gemini
(kunci API hanya ada di server, tidak pernah di aplikasi).

Tiga hal yang harus dipahami sebelum menyentuh kode apa pun:

1. **Setiap fitur mengikuti pola yang sama**: `presentation/` (halaman +
   controller) → `domain/` (model & aturan bisnis) → `data/` (kontrak
   repository + implementasi Supabase-nya).
2. **Aplikasi punya dua mode**: mode **demo** (data hanya di memori, tanpa
   konfigurasi apa pun) dan mode **Supabase** (data asli per akun). Mock/demo
   bukan tambal sulam — ia adalah implementasi repository yang sama.
3. **Navigasi utama hanya disusun di dua tempat**: `lib/app.dart`
   (layar awal & rute) dan `lib/features/home/presentation/home_page.dart`
   (5 tab bawah), dengan `lib/core/navigation/app_shell.dart` yang merakit
   repository Supabase per pengguna.

Detail produk dan cara menjalankan tiap mode ada di [README.md](README.md).
Dokumen ini berfokus pada **cara berkontribusi di kode**.

---

## 2. Prasyarat & Setup

| Kebutuhan | Versi | Untuk apa |
| --- | --- | --- |
| Flutter | ≥ 3.47.0 (Dart `^3.13.0`, lihat `pubspec.yaml`) | Aplikasi |
| Node.js | ≥ 22 | Server AI (`server/`) — hanya jika mengerjakan AI Chat/Voice |
| Supabase CLI + Docker | versi terbaru disarankan | Backend lokal — hanya jika mengerjakan Supabase |
| Python 3 + `psql` | apa adanya | Hanya untuk *regenerate* tipe Dart dari skema DB |

```bash
git clone https://github.com/fuhrerhn/SiFinance.git sifinance
cd sifinance
flutter pub get
flutter doctor   # pastikan toolchain Flutter bersih
```

### Menjalankan aplikasi (pilih satu mode)

| Mode | Perintah | Keterangan |
| --- | --- | --- |
| **Demo** (paling mudah, tanpa backend) | `flutter run -d web-server` | Splash → onboarding → formulir demo → Beranda. Data hanya di memori; hilang saat aplikasi ditutup/di-reload. |
| **Supabase lokal** | `supabase start`, lalu `flutter run -d web-server --web-hostname 127.0.0.1 --web-port 5173 --dart-define-from-file=config/supabase.json` | Salin dulu `config/supabase.example.json` → `config/supabase.json` dan isi URL + publishable key dari `supabase status`. Akun seed lokal: `demo-a@example.com` / `demo-b@example.com`, kata sandi `SiFinanceDemo123!`. |
| **Supabase hosted** | sama seperti lokal, dengan URL HTTPS + publishable key proyek hosted di `config/supabase.json` | Pastikan seluruh migrasi sudah diterapkan dan skema `public` terekspos ke Data API. |
| **AI Chat saja (demo)** | `flutter run -d chrome --dart-define=CHAT_ONLY=true` | Langsung membuka ChatPage dengan `DemoChatService` (balasan contoh). |
| **AI Chat/Voice sungguhan** | terminal 1: `cd server && cp .env.example .env` (isi key) `&& npm start` — terminal 2: `flutter run -d chrome --web-port 5173 --dart-define=CHAT_ONLY=true --dart-define=API_BASE_URL=http://localhost:8080` | Tambahkan `--dart-define-from-file=config/supabase.json` bila pengguna harus login agar AI membaca data akunnya. |

Hal yang paling sering menjebak kontributor baru:

- **Tanpa `--dart-define-from-file=config/supabase.json`, aplikasi selalu mode
  demo** — walaupun berkas konfigurasinya ada. Tabel `transaksi` tidak akan
  bertambah.
- **Android Emulator**: API lokal memakai `http://10.0.2.2:PORT` (bukan
  `localhost`) — berlaku untuk Supabase (`10.0.2.2:54321`) maupun server AI
  (`10.0.2.2:8080`).
- **Mikrofon web** hanya bekerja di `localhost`/HTTPS.
- Berkas `config/supabase.json`, `config/supabase.*.local.json`, dan
  `server/.env` **sudah diabaikan git** (`.gitignore`) — jangan pernah
  memaksanya masuk commit. Gunakan berkas `*.example.*` sebagai templat.

---

## 3. Struktur Repositori

```text
sifinance/
├── lib/
│   ├── main.dart                       # Titik masuk: init tanggal id_ID,
│   │                                   #   Supabase (bila terkonfigurasi)
│   ├── app.dart                        # SiFinanceApp: tema, rute,
│   │                                   #   enum AppStartScreen, CHAT_ONLY
│   ├── core/
│   │   ├── navigation/app_shell.dart   # Merakit repository Supabase + userId
│   │   └── supabase/
│   │       ├── supabase_config.dart    # Baca --dart-define (URL, key, flags)
│   │       ├── supabase_client.dart    # Inisialisasi SupabaseClient
│   │       └── generated/database.g.dart  # ⚠️ hasil generate — JANGAN edit manual
│   └── features/                       # Satu folder per fitur (lihat §4)
│       ├── auth/  splash/  onboarding/  home/
│       ├── dashboard/  manual_logging/  budget/
│       ├── histori_transaksi/  chat/  voice_logging/
├── server/                             # Node.js ≥22, tanpa framework
│   ├── index.mjs                       # Router: GET /health, POST /api/chat, POST /api/voice
│   ├── ai.mjs / voice.mjs              # Pemanggilan Gemini + pemeriksaan topik
│   ├── account.mjs                     # Verifikasi token sesi & baca data akun (RLS)
│   ├── context.md                      # Konteks produk yang diberikan ke model AI
│   ├── .env.example                    # Templat env (GEMINI_API_KEY, SUPABASE_URL, ...)
│   └── *.test.mjs                      # Test server (npm test)
├── supabase/
│   ├── config.toml
│   ├── migrations/                     # Skema PostgreSQL (jangan edit yang lama!)
│   ├── seed.sql                        # Data demo LOKAL saja
│   └── tests/personal_dashboard_rls.test.sql   # Pengujian pgTAP/RLS
├── config/                             # Templat konfigurasi Supabase (Flutter)
├── scripts/generate_supabase_types.py  # Regenerate database.g.dart
├── assets/                             # Font Poppins, ikon SVG/PNG, ilustrasi
│   ├── fonts/  icons/  images/
├── test/                               # Test Flutter (unit + widget + integrasi)
├── android/ ios/ web/ linux/ macos/ windows/   # Target platform Flutter
└── pubspec.yaml                        # Dependensi & aset (assets/fonts wajib didaftarkan di sini)
```

Catatan: nama paket di `pubspec.yaml` saat ini `tekber`, sedangkan nama
produknya SiFinance — itu normal, jangan diubah tanpa kebutuhan.

---

## 4. Peta Kode per Fitur

Pola di dalam setiap folder fitur. Baca tabel ini dari kiri ke kanan untuk
menemukan kode yang Anda cari:

```text
lib/features/<nama_fitur>/
├── domain/        # Model murni + aturan bisnis (tanpa Flutter/Supabase)
├── data/          # Repository: kontrak abstrak + implementasi Supabase
└── presentation/  # Page (UI) + Controller (ChangeNotifier) + widgets/
```

| Fitur | Isi utama | Masuk lewat |
| --- | --- | --- |
| `auth/` | `sign_in_page.dart`, `sign_up_page.dart`, `auth_page.dart` (gerbang reaktif sesi), `auth_repository.dart`, `auth_form.dart` | `AppStartScreen.signIn/signUp`; `AuthPage` menampilkan `AppShell` begitu sesi terbentuk |
| `splash/` | `splash_page.dart` — animasi logo 800 ms, timer default 2200 ms | layar pertama (`AppStartScreen.splash`) |
| `onboarding/` | `onboarding_page.dart` — 4 halaman pengenalan | setelah splash |
| `home/` | `home_page.dart` (kerangka 5 tab + `IndexedStack`), `demo_finance.dart` (repository demo), `home_controller.dart`, `domain/home_snapshot.dart` | `AppStartScreen.home` / `AppShell` |
| `dashboard/` | `dashboard_page.dart`, `dashboard_controller.dart`, `supabase_dashboard_repository.dart`, domain: `dashboard_summary.dart`, `dashboard_period.dart`, `monthly_spending.dart`, `category_spending.dart` | Tab Dashboard |
| `manual_logging/` | `manual_logging_page.dart`, `manual_logging_controller.dart`, `supabase_manual_logging_repository.dart`, `domain/manual_transaction.dart`, widgets: `amount_input.dart`, `logging_sheets.dart` | Tab **Catat** (indeks 2 membuka form sebagai halaman, bukan pindah tab) |
| `budget/` | `budget_page.dart`, `budget_form_page.dart`, `budget_controller.dart`, `supabase_budget_repository.dart`, domain: `budget.dart`, `budget_period.dart` | Tab Budget |
| `histori_transaksi/` | `histori_transaksi_page.dart`, controller, `supabase_histori_transaksi_repository.dart`, domain: `history_filter.dart`, `history_transaction.dart`, `history_day_group.dart` | Tab Transaksi |
| `chat/` | `chat_page.dart`, `chat_widgets.dart`, `chat_fab.dart` (tombol chat mengambang, konstanta `ChatFab.clearance` untuk padding konten), `data/chat_service.dart` (`ApiChatService`/`DemoChatService`), `domain/chat_message.dart` | `ChatFab` di Beranda & form Catat (form: hanya bila `onOpenAiChat` tersedia dan papan ketik tertutup), tombol “Catat Menggunakan AI”, atau mode `CHAT_ONLY` |
| `voice_logging/` | `voice_logging_page.dart`, `data/voice_logging_service.dart`, `voice_recorder.dart` (platform: `recording_file.dart` / `recording_file_web.dart`) | Ikon mikrofon di AI Chat; aktif hanya bila `API_BASE_URL` terisi |

Detail alur data Supabase: `AppShell` (`lib/core/navigation/app_shell.dart`)
merakit semua repository Supabase yang terikat `userId` pengguna yang sedang
masuk, lalu menyerahkannya ke `HomePage`. Tanpa login (mode demo), `HomePage`
memakai `DemoFinance` dan turunannya (`_DemoBudgetRepository`,
`_DemoHistoriTransaksiRepository`) sebagai cadangan.

---

## 5. Cara Membaca Codebase (Urutan yang Disarankan)

Jangan mulai dari file acak. Ikuti urutan ini — setiap langkah hanya
menambah satu konsep:

1. **`lib/main.dart`** — bagaimana aplikasi "hidup": binding Flutter,
   format tanggal `id_ID`, lalu inisialisasi Supabase **hanya bila**
   `SUPABASE_URL` + `SUPABASE_PUBLISHABLE_KEY` valid dan `CHAT_ONLY` tidak
   aktif. Selain itu `client` tetap `null` → mode demo. Hasilnya diteruskan
   ke `SiFinanceApp` dengan `startScreen: splash`.
2. **`lib/app.dart`** — tema Material 3 (biru `0xFF004CFF`, font Poppins),
   rute bernama (`/splash`, `/onboarding`, …), dan pemilihan halaman demo
   vs Supabase per rute. Perhatikan `createChatService()` dibuat sekali di sini.
3. **`lib/core/supabase/supabase_config.dart`** — semua konfigurasi berasal
   dari `--dart-define` (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`,
   `CHAT_ONLY`, `API_BASE_URL`), bukan dari file yang dibaca saat runtime.
4. **`lib/core/navigation/app_shell.dart` + `home_page.dart`** — di sinilah
   seluruh aplikasi dirangkai: repository dibuat, 5 tab disusun dengan
   `IndexedStack` (tab dibuat *lazy* saat pertama dibuka, lalu state-nya
   terjaga), dan penanda `_transactionRevision` menaikkan angka setiap ada
   transaksi baru.
5. **Ambil satu fitur sebagai contoh utuh** — Dashboard adalah yang paling
   bersih: `domain/` (model + hitungan) → `data/dashboard_repository.dart`
   (kontrak) → `data/supabase_dashboard_repository.dart` (query) →
   `presentation/dashboard_controller.dart` (state) →
   `presentation/dashboard_page.dart` (UI) → `presentation/widgets/`.
   Fitur lain mengikuti pola yang sama persis.
6. **Baru kemudian** masuk ke `supabase/migrations/` bila menyentuh data,
   atau ke `server/` bila menyentuh AI.

### Alur data yang harus selalu diingat

```text
Page (UI) → Controller (ChangeNotifier) → Repository (kontrak abstrak)
                                          ├─ SupabaseXxxRepository → Supabase Auth/Data API → PostgreSQL + RLS
                                          └─ DemoFinance (mode demo, hanya di memori)

AI Chat:  ChatPage → ChatService → HTTP POST /api/chat → server Node.js
          → (verifikasi token sesi) → baca transaksi/budget akun tsb. → Gemini
Voice:    VoiceLoggingPage → VoiceLoggingService → POST /api/voice → Gemini
          → pratinjau draft → pengguna konfirmasi → ManualLoggingRepository.save()
```

Dua pola penting yang dipakai di semua controller:

- **Pengaman race condition**: controller menyimpan penghitung `_request`;
  setiap `reload()` baru menaikkan penghitung, hasil permintaan lama yang
  datang terlambat diabaikan. Tiru pola ini (lihat `DashboardController`,
  `BudgetController`, `HistoriTransaksiController`) untuk semua pemuatan
  asinkron baru.
- **Synchronisasi antar-tab**: `HomePage` meneruskan `_transactionRevision`
  ke Dashboard, Budget, dan Histori; `didUpdateWidget()` memuat ulang data
  ketika angkanya berubah. Jangan menambah mekanisme sinkronisasi baru.

Nominal uang disimpan sebagai `numeric(14,2)` di PostgreSQL, tetapi
perhitungan agregasi (dashboard, budget) dikonversi ke satuan sen
(`(amount * 100).round()`) untuk menghindari galat floating-point, lalu
diformat kembali sebagai Rupiah saat ditampilkan. Tanggal selalu
`yyyy-MM-dd` di lapisan repository (`_sqlDate()`).

---

## 6. Resep: Menambah / Mengembangkan Fitur

1. **Buat branch** dari `main` dengan pola yang dipakai tim:
   `feat/<nama-fitur>`, `fix/<masalah>`, `refactor/<area>`
   (contoh nyata di repo: `feature/personal-dashboard`, `fix/kategori`).
2. **Buat folder fitur** `lib/features/<nama>/` dengan struktur §4:
   model di `domain/` (murni, mudah dites), kontrak repository di
   `data/<nama>_repository.dart` sebagai `abstract interface class`,
   implementasi `Supabase<Nama>Repository implements <Nama>Repository`.
3. **Controller** di `presentation/` sebagai `ChangeNotifier` yang mengelola
   state loading/error/data, memakai pengaman `_request` (§5), dan
   menyediakan `reload()` + getter yang dibutuhkan UI.
4. **Page** dalam `StatefulWidget` tipis: inisialisasi controller, dengarkan
   perubahannya, render state loading/error/kosong(data dari demo pun harus
   punya tampilan kosong yang jelas). Widget pendukung taruh di
   `presentation/widgets/`.
5. **Sediakan fallback demo**: tambahkan implementasi demo di
   `lib/features/home/demo_finance.dart` (atau kelas demo sejenis) dan buat
   parameter repository di page bersifat opsional (`?? _demo`). Tanpa ini,
   fitur Anda tidak bisa dicoba dalam mode demo.
6. **Rangkai di pusatnya**: injeksikan repository Supabase di
   `lib/core/navigation/app_shell.dart`. Bila fitur adalah tab utama,
   daftarkan di `HomePage` (ingat: indeks tab Catat khusus membuka halaman).
   Bila butuh layar awal/rute baru, perbarui `AppStartScreen` di `lib/app.dart`.
7. **Butuh perubahan skema DB?** Buat migrasi **baru** di
   `supabase/migrations/<timestamp>_<nama>.sql` — jangan edit migrasi yang
   sudah ada. Tambahkan kebijakan RLS untuk kepemilikan data, perbarui
   `seed.sql` hanya untuk data demo lokal, tambahkan skenario ke
   `supabase/tests/personal_dashboard_rls.test.sql`, lalu regenerate tipe:

   ```bash
   python3 scripts/generate_supabase_types.py postgresql://postgres:postgres@127.0.0.1:54322/postgres
   ```

   Tabel memakai nama Indonesia: `akun`, `kategori`, `transaksi`, `budget`,
   `family_group`, `sesi_ai_chatbot`, `chat`. Kategori adalah referensi
   bersama (boleh dibaca pengguna terautentikasi); transaksi/budget/akun
   hanya boleh diakses pemiliknya lewat RLS.
8. **Aset baru** (ikon/ilustrasi/font) taruh di `assets/` dan daftarkan di
   `pubspec.yaml` — aset yang tidak terdaftar tidak akan ikut ter-bundle.
9. **Tulis test** mengikuti pola `test/`: `<fitur>_test.dart` untuk unit,
   `<fitur>_widget_test.dart` untuk widget. Lihat `dashboard_test.dart` dan
   `manual_logging_test.dart` sebagai contoh.
10. **Verifikasi** (§8) lalu buka PR dengan deskripsi: masalah yang
    diselesaikan, cara menguji (mode demo dan/atau Supabase), dan tangkapan
    layar bila menyentuh UI.

---

## 7. Server AI (`server/`)

Node.js ≥ 22, murni `node:http` (tanpa framework), dijalankan dengan
`node --env-file=.env index.mjs`.

| Berkas | Tanggung jawab |
| --- | --- |
| `index.mjs` | Router HTTP: `GET /health`, `POST /api/chat`, `POST /api/voice`; batas ukuran body, CORS/origin, rate limit per IP |
| `ai.mjs` | Alur chat ke Gemini: pemeriksaan topik masuk → jawaban (konteks produk dari `context.md`) → pemeriksaan jawaban; penolakan statis bila pemeriksaan tidak valid |
| `voice.mjs` | Transkripsi + ekstraksi draft transaksi dari audio, dengan pemetaan kategori |
| `account.mjs` | Verifikasi token sesi Supabase dari aplikasi, lalu membaca transaksi 6 bulan terakhir + budget aktif **dengan token pengguna yang sama** |
| `context.md` | Konteks produk SiFinance yang diberikan ke model — ubah di sini bila ingin mengubah perilaku AI, bukan di kode prompt yang tersebar |

Aturan keamanan yang tidak boleh dilanggar:

- **Kunci Gemini hanya di `server/.env`** (`GEMINI_API_KEY`). Model dapat
  diganti lewat `GEMINI_MODEL` (bawaan `gemini-flash-lite-latest`).
- **Jangan pernah memakai service-role key**, dan jangan menerima `user_id`
  dari aplikasi. Server hanya menerima token sesi, memverifikasinya ke
  Supabase Auth, membatasi baris lewat RLS *dan* filter `user_id` hasil
  verifikasi. AI tidak boleh mengklaim mengakses data yang tidak dikirimkan
  kepadanya.
- Di Flutter, `API_BASE_URL` kosong berarti `DemoChatService` (tanpa server);
  terisi berarti `ApiChatService`. Fitur voice hanya dibuat bila URL itu valid.
- Satu percakapan yang lolos pemeriksaan memerlukan tiga panggilan model —
  sadari kuota free tier saat mengubah alur di `ai.mjs`.

---

## 8. Pengujian & Checklist Verifikasi

Jalankan sesuai area yang Anda sentuh. Semuanya harus hijau sebelum PR:

```bash
# Flutter (wajib untuk perubahan lib/)
flutter analyze
flutter test                       # atau satu berkas: flutter test test/manual_logging_test.dart

# Server AI (wajib untuk perubahan server/)
cd server && npm test              # node --test: ai.test.mjs, voice.test.mjs, account.test.mjs

# Supabase lokal (saat stack aktif; wajib untuk perubahan skema/RLS)
supabase db lint --schema public,private --fail-on warning
supabase test db
flutter test test/supabase_integration_test.dart \
  --dart-define-from-file=config/supabase.json \
  --dart-define=RUN_SUPABASE_INTEGRATION=true
```

Pemetaan test yang ada: `test/supabase_integration_test.dart` (login dua akun
demo, isolasi data, registrasi, sesi), `supabase/tests/*.sql` (kebijakan RLS),
`server/*.test.mjs` (penolakan topik di luar keuangan, validasi payload &
lampiran, galat kuota/API key, endpoint HTTP). Perilaku model AI nyata
bersifat probabilistik — test server memakai dependensi uji, bukan panggilan
model sungguhan; jangan membuat test yang bergantung pada model live.

Tips menjalankan test integrasi: gunakan konfigurasi Supabase **lokal**
(`supabase start`) agar registrasi uji tidak menambah akun ke proyek hosted.

---

## 9. Konvensi Kode & Kontribusi

- **Format**: jalankan `dart format .` sebelum commit. Lint mengikuti
  `analysis_options.yaml` (flutter_lints) — perbaiki warning, jangan
  menumpuk `// ignore:` tanpa alasan.
- **Bahasa**: antarmuka dan pesan galat untuk pengguna dalam **Bahasa
  Indonesia**; identifier kode mengikuti konvensi Dart (berkas
  `snake_case.dart`, kelas `PascalCase`, anggota `camelCase`). Nama fitur
  dan tabel DB mengikuti pola Indonesia yang sudah ada (`histori_transaksi`,
  `transaksi_pribadi`, …) — konsisten dengan kode di sekitarnya.
- **Commit**: prefix konvensional berbahasa Indonesia, contoh dari riwayat
  repo: `feat: hapus budget, …`, `fix(ai): pakai model Gemini yang tersedia`,
  `chore: tambah migrasi kategori sesuai Figma`. Satu commit = satu perubahan
  yang bisa dijelaskan.
- **PR kecil dan fokus**: jangan mencampur refactor struktur dengan fitur.
  Sebutkan mode pengujian (demo/Supabase) di deskripsi PR.
- **Jangan edit** `lib/core/supabase/generated/database.g.dart` secara
  manual, dan jangan edit migrasi lama — selalu buat migrasi baru.
- **Secret**: `server/.env`, `config/supabase.json`, dan
  `config/supabase.*.local.json` tidak boleh masuk git (sudah di-`.gitignore`).
  Bila ragu, cek `git status` sebelum commit.

---

## 10. Troubleshooting yang Paling Sering Terjadi

| Gejala | Penyebab umum | Perbaikan |
| --- | --- | --- |
| Aplikasi selalu mode demo padahal konfigurasi ada | Lupa `--dart-define-from-file=config/supabase.json` | Tambahkan flag itu ke perintah `flutter run` |
| Login Supabase gagal / sesi tidak tersimpan | URL/key salah, atau membuka origin berbeda dari sesi sebelumnya | Periksa `config/supabase.json` dari `supabase status`; gunakan origin yang sama (mis. `127.0.0.1:5173`) |
| AI Chat selalu membalas contoh demo | `API_BASE_URL` kosong | Jalankan server (`cd server && npm start`) dan setel `--dart-define=API_BASE_URL=http://localhost:8080` |
| Dari Android Emulator tidak bisa terhubung | `localhost` di emulator menunjuk ke emulator itu sendiri | Pakai `http://10.0.2.2:<port>` untuk Supabase maupun server AI |
| Ikon mikrofon tidak muncul / rekaman gagal | `API_BASE_URL` tidak valid, atau bukan localhost/HTTPS | Setel `API_BASE_URL` (lihat §4 voice_logging); buka lewat `localhost` |
| Transaksi baru tidak muncul di tab lain | Tab belum pernah dibuka, atau penanda revisi tidak naik | Simpan lewat alur Catat yang diteruskan `HomePage`; tab yang sudah dibuka memuat ulang otomatis |
| `flutter analyze` mengeluh soal versi SDK | Flutter < 3.47.0 / Dart tidak sesuai `pubspec.yaml` | `flutter upgrade`, lalu `flutter pub get` |

---

## 11. Arah Pengembangan Selanjutnya

Dari kode dan README saat ini, area yang memang masih terbuka (verifikasi
langsung di kode sebelum mulai — dokumen proposal bisa tertinggal dari `main`):

- Menyimpan riwayat percakapan AI Chat ke tabel `sesi_ai_chatbot`/`chat`
  (skema sudah ada; saat ini percakapan hanya hidup selama halaman terbuka).
- Antarmuka Family Group + pengaturan privasi keluarga (fondasi tabel
  `family_group` sudah ada).
- Memperluas cakupan test untuk fitur yang tumbuh (voice logging,
  penghapusan budget, periode mingguan/tahunan).

## Referensi

- [README.md](README.md) — fitur, cara menjalankan semua mode, pemetaan skema CDR
- Prototipe desain: https://sifinance.framer.website/
- `personal-dashboard-supabase.md` — catatan implementasi dashboard Supabase
