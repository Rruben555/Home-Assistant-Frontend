# Home Assistant — Aplikasi Manajemen Aktivitas Rumah Tangga

Aplikasi Flutter untuk membantu keluarga mengelola pekerjaan rumah (household chores) secara bersama. Pengguna dapat membuat keluarga, mengundang anggota menggunakan kode keluarga, membagikan tugas, memantau penyelesaian tugas, melihat riwayat, dan menggunakan chatbot untuk memperoleh saran terkait pekerjaan rumah.

Aplikasi menggunakan **Firebase Authentication** untuk autentikasi pengguna dan **Cloud Firestore** untuk menyimpan data keluarga, anggota, serta tugas. Fitur chatbot terhubung ke **Groq API** dengan model `openai/gpt-oss-120b`.

## Fitur Utama

| Modul | Fitur |
|---|---|
| Autentikasi | Daftar akun, masuk, keluar, ubah profil, ganti kata sandi, dan reset kata sandi melalui email |
| Manajemen keluarga | Membuat keluarga, bergabung menggunakan kode undangan, melihat daftar keluarga, dan memilih keluarga aktif |
| Manajemen anggota | Menambahkan, mengubah, dan menghapus anggota keluarga serta mengatur peran Admin atau Anggota |
| Manajemen tugas (Chores) | Membuat, melihat, mengubah, dan menghapus tugas; menentukan anggota yang bertanggung jawab dan jadwal tugas |
| Penyelesaian tugas | Anggota dapat menyelesaikan tugas sesuai hak akses; status dan waktu penyelesaian disimpan |
| Riwayat | Melihat riwayat tugas yang telah diselesaikan |
| Chatbot | Mengirim pertanyaan dan memperoleh jawaban AI terkait pekerjaan rumah melalui Groq API |
| Sinkronisasi | Data anggota dan tugas keluarga diperbarui melalui listener Cloud Firestore |
| Antarmuka | Tampilan responsif dengan navigasi dan komponen UI yang digunakan bersama |

## Teknologi

- **Flutter** dan **Dart** — aplikasi lintas platform.
- **Firebase Core** — inisialisasi Firebase.
- **Firebase Authentication** — registrasi dan autentikasi email/kata sandi.
- **Cloud Firestore** — penyimpanan data keluarga, anggota, dan tugas.
- **HTTP** — komunikasi dengan endpoint Groq API.
- **Groq API** — layanan chatbot dengan model `openai/gpt-oss-120b`.

## Prasyarat

Pastikan perangkat pengembangan telah memiliki:

- Flutter SDK dan Dart SDK yang kompatibel dengan versi proyek.
- Android Studio atau Visual Studio Code.
- Google Chrome untuk menjalankan versi web, atau emulator/perangkat Android.
- Akun Google/Firebase dan sebuah proyek Firebase.
- API key Groq untuk menggunakan chatbot.

Periksa instalasi Flutter dengan:

```bash
flutter doctor
```

## Setup Proyek

### 1. Siapkan source code

Clone repository atau buka folder proyek yang sudah tersedia:

```bash
git clone <URL_REPOSITORY>
cd <NAMA_FOLDER_PROYEK>
```

Jika source code yang digunakan hanya berisi folder `lib/`, salin folder tersebut ke root proyek Flutter yang telah memiliki `pubspec.yaml`.

### 2. Pasang dependensi

Pastikan dependensi berikut tersedia pada bagian `dependencies` di `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: any
  firebase_auth: any
  cloud_firestore: any
  http: any
```

Kemudian jalankan:

```bash
flutter pub get
```

Gunakan versi paket yang kompatibel dengan Flutter SDK dan konfigurasi proyek.

### 3. Konfigurasi Firebase

1. Buat proyek melalui [Firebase Console](https://console.firebase.google.com/).
2. Tambahkan aplikasi Android dan/atau Web sesuai target yang akan dijalankan.
3. Aktifkan **Authentication → Sign-in method → Email/Password**.
4. Buat database **Cloud Firestore**.
5. Pasang FlutterFire CLI jika belum tersedia:

   ```bash
   dart pub global activate flutterfire_cli
   ```

6. Dari root proyek, jalankan:

   ```bash
   flutterfire configure
   ```

7. Pilih proyek Firebase dan platform yang digunakan. Perintah tersebut akan menghasilkan atau memperbarui `lib/firebase_options.dart`.
8. Pastikan konfigurasi Firebase sesuai dengan proyek yang digunakan.

Aplikasi memanggil `Firebase.initializeApp()` sebelum `runApp()`, sehingga konfigurasi Firebase wajib tersedia agar aplikasi dapat dijalankan.

> **Catatan keamanan:** Atur Firebase Security Rules untuk membatasi akses data berdasarkan identitas pengguna dan keanggotaan keluarga. Jangan menggunakan aturan Firestore yang mengizinkan semua orang membaca dan menulis data pada aplikasi yang digunakan secara nyata.

### 4. Konfigurasi Firestore

Kode aplikasi menggunakan struktur koleksi berikut:

```text
families/
  {familyId}/
    name
    code
    createdBy
    memberUids[]
    adminUids[]
    createdAt

    members/
      {memberId}/
        name
        email
        role
        userId
        createdAt

    chores/
      {choreId}/
        name
        assigneeId
        instructions
        scheduledAt
        isCompleted
        completedAt
        createdAt

familyCodes/
  {inviteCode}/
    familyId
    name
```

Keterangan:

- `families` menyimpan data keluarga.
- `familyCodes` digunakan untuk menemukan keluarga berdasarkan kode undangan.
- `members` merupakan subkoleksi anggota pada setiap keluarga.
- `chores` merupakan subkoleksi tugas pada setiap keluarga.
- `memberUids` menyimpan UID pengguna yang menjadi anggota keluarga.
- `role` pada dokumen anggota menggunakan nilai `admin` atau `member`.

Field dan tipe data mengikuti implementasi repository pada source code. Pastikan Security Rules Firestore disesuaikan dengan struktur tersebut.

### 5. Konfigurasi API Key Chatbot

Chatbot menggunakan Groq API. API key diberikan melalui compile-time environment variable `CHATBOT_API_KEY`, bukan ditulis langsung pada source code.

Jalankan aplikasi dengan:

```bash
flutter run -d chrome --dart-define=CHATBOT_API_KEY=API_KEY_GROQ
```

Untuk Android:

```bash
flutter run --dart-define=CHATBOT_API_KEY=API_KEY_GROQ
```

Ganti `API_KEY_GROQ` dengan API key yang dibuat melalui [Groq Console](https://console.groq.com/).

Konfigurasi model pada repository saat ini:

```text
Model    : openai/gpt-oss-120b
Endpoint : https://api.groq.com/openai/v1/chat/completions
```

Jika API key tidak diberikan, aplikasi tetap dapat dibuka, tetapi permintaan chatbot akan menampilkan pesan bahwa chatbot belum dapat digunakan.

> **Penting:** `--dart-define` bukan tempat penyimpanan rahasia yang aman untuk aplikasi client yang didistribusikan ke publik. Untuk penggunaan produksi, pindahkan pemanggilan Groq API ke backend/server dan simpan API key di environment variable server.

## Menjalankan Aplikasi

Dari root proyek, jalankan:

```bash
flutter pub get
flutter run -d chrome --dart-define=CHATBOT_API_KEY=API_KEY_GROQ
```

Perintah untuk target lain:

```bash
# Android atau perangkat/emulator default
flutter run --dart-define=CHATBOT_API_KEY=API_KEY_GROQ

# Perangkat tertentu
flutter devices
flutter run -d <device-id> --dart-define=CHATBOT_API_KEY=API_KEY_GROQ
```

Jika hanya ingin menguji fitur selain chatbot, API key dapat dikosongkan:

```bash
flutter run -d chrome --dart-define=CHATBOT_API_KEY=
```

## Peran Pengguna

Aplikasi memiliki dua peran anggota dalam sebuah keluarga:

| Peran | Keterangan |
|---|---|
| Admin | Mengelola keluarga, anggota, dan tugas sesuai aturan akses aplikasi |
| Anggota | Melihat data keluarga dan menjalankan tugas yang ditugaskan kepadanya |

Hak akses diperiksa melalui policy pada aplikasi. Akses ke data di Firestore juga harus dilindungi menggunakan Firebase Security Rules; pemeriksaan di sisi aplikasi saja tidak cukup untuk keamanan produksi.

## Skenario Simulasi

Skenario berikut dapat digunakan untuk mendemonstrasikan alur utama aplikasi. Hasil yang ditampilkan bergantung pada data yang tersedia di Firebase dan akun yang digunakan.

### 1. Registrasi dan masuk
1. Buka aplikasi dan pilih halaman **Daftar**.
2. Isi nama, email, dan kata sandi, kemudian kirim formulir.
3. Keluar dari akun jika diperlukan, lalu masuk menggunakan akun yang telah dibuat.
4. Coba masuk dengan kredensial yang salah.

**Hasil yang diharapkan:** akun dibuat melalui Firebase Authentication. Pengguna dapat masuk menggunakan email dan kata sandi yang benar, sedangkan kredensial yang salah akan ditolak.

### 2. Membuat keluarga
1. Masuk menggunakan akun yang belum tergabung dalam keluarga.
2. Pada halaman pilihan keluarga, pilih opsi **Buat keluarga**.
3. Masukkan nama keluarga dan simpan.

**Hasil yang diharapkan:** dokumen keluarga dibuat di Cloud Firestore, kode undangan dihasilkan, dan pembuat keluarga tercatat sebagai Admin serta anggota keluarga tersebut.

### 3. Bergabung dengan keluarga
1. Siapkan kode undangan dari keluarga yang sudah dibuat.
2. Masuk menggunakan akun lain.
3. Pilih opsi **Gabung keluarga**, lalu masukkan kode undangan.
4. Kirim formulir untuk bergabung.

**Hasil yang diharapkan:** kode undangan digunakan untuk menemukan keluarga. Pengguna ditambahkan sebagai anggota dan keluarga tersebut muncul pada daftar keluarga pengguna.

### 4. Mengelola anggota keluarga
1. Masuk sebagai Admin dan buka halaman **Anggota**.
2. Tambahkan anggota dengan mengisi data yang diminta.
3. Ubah data anggota atau perannya jika diperlukan.
4. Coba lakukan tindakan pengelolaan menggunakan akun Anggota.

**Hasil yang diharapkan:** perubahan anggota tersimpan pada subkoleksi `members` di Firestore. Tindakan yang tidak diizinkan oleh peran pengguna akan ditolak oleh pemeriksaan hak akses aplikasi.

### 5. Mengelola tugas rumah
1. Masuk sebagai Admin.
2. Buka halaman tugas dan pilih **Tambah tugas**.
3. Isi nama tugas, instruksi, jadwal, dan anggota yang ditugaskan.
4. Simpan tugas, lalu buka detail tugas tersebut.
5. Ubah atau hapus tugas untuk menguji fungsi pengelolaan.

**Hasil yang diharapkan:** data tugas tersimpan pada subkoleksi `chores` milik keluarga yang sedang dipilih. Daftar tugas menampilkan data sesuai keluarga aktif.

### 6. Menyelesaikan tugas
1. Masuk menggunakan akun anggota yang memiliki tugas.
2. Buka daftar tugas dan pilih tugas yang ditugaskan kepadanya.
3. Tandai tugas sebagai selesai.
4. Periksa status tugas dan halaman riwayat.

**Hasil yang diharapkan:** status tugas berubah menjadi selesai dan waktu penyelesaian dicatat di Firestore. Pengguna hanya dapat menyelesaikan tugas sesuai aturan hak akses aplikasi.

### 7. Sinkronisasi data
1. Buka aplikasi menggunakan dua sesi/perangkat yang masuk ke keluarga yang sama.
2. Dari satu sesi, ubah data anggota atau tugas.
3. Amati tampilan pada sesi lainnya.

**Hasil yang diharapkan:** perubahan pada data yang didengarkan melalui listener Cloud Firestore akan diperbarui pada sesi lain setelah perubahan diterima.

### 8. Chatbot AI
1. Buka tab **Chatbot/AI**.
2. Ketik pertanyaan terkait pekerjaan rumah atau pilih saran yang tersedia jika ditampilkan.
3. Kirim pesan dan tunggu respons.

**Hasil yang diharapkan:** aplikasi mengirim permintaan ke Groq API menggunakan model `openai/gpt-oss-120b` dan menampilkan jawaban chatbot. Jika API key belum diatur, koneksi gagal, atau layanan menolak permintaan, aplikasi menampilkan pesan kesalahan yang sesuai.

### 9. Profil dan keluar
1. Buka halaman **Profil**.
2. Ubah nama profil atau ganti kata sandi dengan mengisi kredensial yang diminta.
3. Uji fitur reset kata sandi jika diperlukan.
4. Pilih **Keluar** dan konfirmasi.

**Hasil yang diharapkan:** perubahan profil atau kata sandi diproses melalui Firebase Authentication. Setelah keluar, sesi pengguna dibersihkan dan aplikasi kembali ke halaman masuk.

### 10. Tampilan responsif
1. Jalankan aplikasi pada Chrome.
2. Ubah lebar jendela browser atau gunakan mode perangkat pada Developer Tools.
3. Periksa tampilan pada ukuran layar kecil dan besar.

**Hasil yang diharapkan:** konten menyesuaikan ukuran area tampilan dan tetap berada dalam batas lebar konten yang ditentukan aplikasi.

## Struktur Folder

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── bootstrap.dart
│   ├── di/
│   ├── routes/
│   ├── shell/
│   └── theme/
├── cores/
│   ├── config/
│   ├── constants/
│   ├── errors/
│   ├── firebase/
│   ├── notification/
│   ├── timezone/
│   ├── ui/
│   └── utils/
├── features/
│   ├── auth/
│   ├── chatbot/
│   ├── chores/
│   ├── family/
│   ├── members/
│   └── profile/
├── shared/
│   ├── policies/
│   ├── role/
│   └── session/
└── firebase_options.dart
```

Ringkasan tanggung jawab:

- `app/` — konfigurasi aplikasi, bootstrap, dependency injection, routing, dan navigasi.
- `cores/` — konfigurasi inti, penanganan error, integrasi Firebase, utilitas, dan komponen UI bersama.
- `features/` — implementasi fitur berdasarkan domain, data repository, controller, dan presentation.
- `shared/` — session, role, serta policy yang digunakan lintas fitur.
- `firebase_options.dart` — konfigurasi Firebase yang dihasilkan FlutterFire CLI.

## Catatan dan Batasan

- **Firebase wajib dikonfigurasi.** Aplikasi menggunakan Firebase Authentication dan Cloud Firestore. Pastikan `firebase_options.dart` dihasilkan melalui `flutterfire configure` dan sesuai dengan proyek Firebase yang digunakan.
- **Data tersimpan di Cloud Firestore.** Perubahan data keluarga, anggota, dan tugas tidak lagi hanya berada di memori lokal aplikasi. Data yang dapat diakses tetap bergantung pada akun, keluarga aktif, koneksi, dan aturan keamanan Firestore.
- **Keamanan database perlu dikonfigurasi.** Pemeriksaan role/policy di sisi aplikasi bukan pengganti Firebase Security Rules. Aturan Firestore harus membatasi akses berdasarkan identitas pengguna dan keanggotaan keluarga.
- **Chatbot membutuhkan API key dan internet.** Tanpa `CHATBOT_API_KEY` yang valid, chatbot tidak dapat mengirim permintaan ke Groq API.
- **API key pada aplikasi client bukan rahasia.** Nilai yang diberikan melalui `--dart-define` dapat diekstrak dari aplikasi hasil build. Untuk penggunaan produksi, pemanggilan Groq API sebaiknya dipindahkan ke backend dan API key disimpan di environment variable server.
- **Notifikasi belum aktif.** `AppNotifications.init()` saat ini masih berupa inisialisasi kosong, sehingga notifikasi pengingat sungguhan belum tersedia.
- **Sinkronisasi realtime bergantung pada koneksi.** Listener Firestore memperbarui cache aplikasi ketika snapshot diterima; gangguan jaringan atau aturan akses yang tidak sesuai dapat menghambat pemuatan dan pembaruan data.
- **Ketersediaan chatbot bergantung pada layanan eksternal.** Gangguan jaringan, batas penggunaan, API key, atau layanan Groq dapat menyebabkan permintaan chatbot gagal.

## Dokumentasi Lain

- [`docs/DOKUMEN_RINGKAS.md`](docs/DOKUMEN_RINGKAS.md) — persona, peta layar, model data, pembagian kontribusi
- [`docs/MATRIKS_UJI.md`](docs/MATRIKS_UJI.md) — matriks 24 uji beserta bukti perbaikan

