# 🌱 Tanamin Mobile

Aplikasi mobile berbasis **Flutter** untuk pengingat perawatan tanaman yang terintegrasi dengan layanan web **Tanamin (PWS)**, membantu pemula dan pecinta tanaman merawat tanamannya secara konsisten melalui jadwal otomatis dan skor **Jejak Hijau**.

---

## 📖 Deskripsi Aplikasi

**Tanamin** adalah aplikasi pengingat perawatan tanaman berbasis mobile yang membantu pemula *urban farming* dan pecinta tanaman hias agar tidak lagi kehilangan tanaman karena lupa jadwal penyiraman atau pemupukan. Banyak orang mulai tertarik berkebun di rumah, tetapi berhenti di tengah jalan karena tanamannya mati akibat jadwal perawatan yang terlewat—bukan karena kurang niat, melainkan karena tidak adanya sistem pengingat yang disesuaikan dengan kebutuhan tiap jenis tanaman.

Aplikasi Flutter ini menghadirkan akses mobile yang praktis ke seluruh ekosistem Tanamin, memungkinkan pengguna memantau jadwal perawatan harian langsung dari smartphone, mencatat perkembangan tanaman kapan saja, dan mempertahankan konsistensi lewat sistem gamifikasi skor **"Jejak Hijau"**. Aplikasi ini mendukung gaya hidup *Sustainable Living* pada sub-tema **Urban Farming & Biodiversity**.

---

## 👥 Anggota Kelompok

| Nama | NPM |
|---|---|
| Finna Aprilia | 2506538110 |
| Rebeccaniaga Napitupulu | 2506598394 |
| Nicholas | 2506537165 |
| Wien Muhammad Hafizhurrohman | 2506624461 |
| Faiz Kusumadinata | 2406426196 |

---

## 🧩 Daftar Modul & Pembagian Kerja

Berikut adalah daftar modul yang diimplementasikan pada aplikasi Flutter beserta pembagian tanggung jawab masing-masing anggota kelompok:

| No. | Modul | Deskripsi Fungsionalitas | Penanggung Jawab | NPM |
|---|---|---|---|---|
| 1 | **Autentikasi & Profil Pengguna** | Registrasi akun baru, login berbasis sesi/cookie, logout, serta melihat dan memperbarui profil pengguna. | Finna Aprilia | 2506538110 |
| 2 | **Catatan & Jurnal Pribadi (Plant Notes)** | Pencatatan jurnal teks sederhana untuk mendokumentasikan progres pertumbuhan atau kejadian penting pada tiap tanaman. | Rebeccaniaga Napitupulu | 2506598394 |
| 3 | **Jadwal & Pengingat Perawatan** | Mengatur interval penyiraman dan pemupukan per tanaman, tampilan halaman *"Tugas Hari Ini"*, serta pencatatan log riwayat perawatan. | Nicholas | 2506537165 |
| 4 | **Integrasi Public API Data Tanaman** | Pencarian spesies tanaman beserta informasi kebutuhan cahaya & air dari API eksternal, pengisian otomatis rekomendasi jadwal, dan CRUD data tanaman pribadi. | Wien Muhammad Hafizhurrohman | 2506624461 |
| 5 | **Skor Jejak Hijau, Statistik & Admin** | Sistem gamifikasi (skor dan *badge* konsistensi perawatan), tampilan statistik pribadi, serta fitur moderasi data dan pemantauan statistik global untuk Admin. | Faiz Kusumadinata | 2406426196 |

---

## 👤 Peran Pengguna (Aktor)

1. **Pengguna (Member)**
   - Melakukan registrasi dan login ke dalam aplikasi.
   - Menambahkan, mengubah, dan menghapus koleksi tanaman pribadi (baik secara manual maupun dari rekomendasi data tanaman).
   - Melihat daftar jadwal perawatan harian (*Tugas Hari Ini*) dan menandai tugas yang telah selesai.
   - Membuat, membaca, mengedit, dan menghapus catatan jurnal perkembangan tanaman (*Plant Notes*).
   - Memantau skor **Jejak Hijau**, *badge*, serta statistik konsistensi perawatan pribadi.


---

## 🔄 Alur Pengintegrasian Data (Flutter ↔ Django PWS)

Aplikasi mobile **Tanamin (Flutter)** terhubung langsung dengan situs web **Tanamin** dari Proyek Tengah Semester (PTS) yang di-deploy pada **PWS (Pacil Web Service)** menggunakan arsitektur *client-server* melalui **Web Service Django / Django REST Framework (DRF)** dengan pertukaran data berformat **JSON**.

### 1. Mekanisme Autentikasi & Manajemen Sesi (`pbp_django_auth`)
- Aplikasi Flutter menggunakan paket `pbp_django_auth` (`CookieRequest`) untuk berkomunikasi dengan *endpoint* autentikasi pada server Django di PWS.
- Saat pengguna melakukan **Login** atau **Register** di Flutter, aplikasi mengirimkan kredensial melalui HTTP `POST` ke *endpoint* autentikasi Django (misalnya `/auth/login/` atau `/api/auth/login/`).
- Server Django memvalidasi kredensial dan mengembalikan respons JSON beserta *session cookie* (`sessionid` dan `csrftoken`).
- `CookieRequest` menyimpan *cookie* sesi tersebut secara lokal di perangkat sehingga setiap permintaan HTTP berikutnya otomatis menyertakan identitas dan hak akses pengguna (*Member* atau *Admin*).

### 2. Pertukaran Data CRUD (JSON Serialization)
- **Pengambilan Data (`GET`):** Saat membuka halaman daftar tanaman, jadwal hari ini, catatan (*Plant Notes*), atau statistik skor Jejak Hijau, aplikasi Flutter mengirimkan permintaan HTTP `GET` ke *endpoint* JSON/DRF di server PWS. Server mengembalikan respons JSON yang kemudian di-*parse* menjadi objek model Dart (menggunakan `fromJson`).
- **Pembuatan, Pembaruan, & Penghapusan Data (`POST` / `PUT` / `DELETE`):** Saat pengguna menambah tanaman baru, menandai jadwal siram/pupuk selesai, atau menulis catatan jurnal, Flutter mengonversi input pengguna menjadi payload JSON (`toJson`) dan mengirimkannya ke *endpoint* terkait di Django. Server memvalidasi data, memperbarui basis data, menghitung ulang skor **Jejak Hijau** jika relevan, dan mengembalikan status keberhasilan beserta data terbaru dalam format JSON.

### 3. Integrasi Data Spesies Tanaman (Public API)
- Untuk modul pencarian jenis tanaman, aplikasi Flutter mengakses *endpoint* pencarian pada backend Django PWS (yang bertindak sebagai *proxy* maupun penyedia data *seeding* dari **Perenual Plant API**).
- Hasil pencarian berupa informasi kebutuhan air dan cahaya dikirimkan dalam format JSON ke Flutter untuk mengisi formulir jadwal perawatan tanaman secara otomatis.

### 4. Sinkronisasi Lintas Platform
- Karena aplikasi Flutter dan situs web Tanamin di PWS mengakses **basis data dan backend Django yang sama**, setiap perubahan data yang dilakukan melalui aplikasi mobile (seperti menyelesaikan jadwal penyiraman atau menambah catatan baru) akan langsung tersinkronisasi dan terlihat secara *real-time* ketika pengguna membuka situs web Tanamin di browser, begitu pula sebaliknya.

---

## 🔄 Endpoint (Flutter ↔ Django PWS)
## Katalog Plant

| Method | Endpoint | Deskripsi | Auth |
|---|---|---|---|
| GET | `/api/plants/` | List katalog tanaman | Tidak |
| POST | `/api/plants/` | Tambah tanaman ke katalog | Ya |
| GET | `/api/plants/<id>/` | Detail tanaman | Tidak |
| PUT/PATCH | `/api/plants/<id>/` | Update tanaman | Ya |
| DELETE | `/api/plants/<id>/` | Hapus tanaman | Ya |

## Kebun User (GardenPlant)
| Method | Endpoint | Deskripsi | Auth |
|---|---|---|---|
| GET | `/api/plants/garden/` | List tanaman milik user | Ya |
| POST | `/api/plants/garden/` | Tambah tanaman ke kebun | Ya |
| GET | `/api/plants/garden/<id>/` | Detail tanaman di kebun | Ya |
| PUT/PATCH | `/api/plants/garden/<id>/` | Update tanaman di kebun | Ya |
| DELETE | `/api/plants/garden/<id>/` | Hapus tanaman dari kebun | Ya |


## Autentikasi

| Method | Endpoint | Deskripsi | Auth |
|---|---|---|---|
| POST | `/api/auth/register/` | Daftar akun baru | Tidak |
| POST | `/api/auth/login/` | Masuk | Tidak |
| POST | `/api/auth/logout/` | Keluar | Ya |
| GET | `/api/auth/me/` | Profil user yang sedang login | Ya |
| PATCH | `/api/auth/me/` | Edit profil dan foto (`multipart`) | Ya |

## Catatan & Jurnal (Notes)

| Method | Endpoint | Deskripsi | Auth |
|---|---|---|---|
| GET | `/api/notes/` | Mengambil daftar catatan milik user yang sedang login | Ya |
| POST | `/api/notes/` | Menambahkan catatan baru | Ya |
| GET | `/api/notes/<id>/` | Mengambil detail satu catatan | Ya |
| PUT/PATCH | `/api/notes/<id>/` | Memperbarui catatan | Ya |
| DELETE | `/api/notes/<id>/` | Menghapus catatan | Ya |

## Model Jadwal & Pengingat

| Method | Endpoint | Deskripsi | Auth |
|---|---|---|---|
| GET | `/api/schedules/today/` | Mengambil informasi tugas harian dan pengingat | Ya |
| GET | `/api/schedules/tasks/` | Informasi terkait status keseluruhan tugas | Ya |
| GET | `/api/schedules/tasks/<id>/` | Informasi terkait tugas tersebut | Ya |
| POST | `/api/schedules/tasks/<id>/complete/` | Menambahkan rincian tugas yang diselesaikan yang akan ditampilkan di log | Ya |
| GET | `/api/schedules/logs/` | Menampilkan log tugas dan kegiatan yang sudah diselesaikan | Ya |
| GET | `/api/schedules/summary/` | Menampilkan status "missed_streak" atau incomplete daily tasks | Ya |

## Jejak Hijau (Green Track)

| Method | Endpoint | Deskripsi | Auth |
|---|---|---|---|
| GET | `/api/users/` | Mengambil daftar pengguna dan tanaman mereka (khusus admin). | Admin |
| GET | `/api/users/<id>/` | Mengambil daftar tanaman-tanaman yang dimiliki pengguna beserta detail dari tanaman masing-masing. | Admin |
| GET | `/api/greentrack/<id>/` | Mengambil detail akun gamifikasi pengguna berupa nama Green Track, deskripsi, level, pertumbuhan XP, dan badge. | Ya |
| POST | `/api/greentrack/` | Menciptakan Green Track pengguna. | Ya |
| GET | `/api/greentrack/` | Mengambil daftar pengguna yang sudah terdaftar dalam Green Track (khusus admin). | Admin |
| PUT/PATCH | `/api/greentrack/<id>/` | Mengubah nama dan deskripsi Green Track pengguna. | Ya |
| DELETE | `/api/greentrack/<id>/` | Menghapus Green Track pengguna. | Ya |

## Repositori Terkait
Website Django (Proyek Tengah Semester): PBP-KEL-11/proyek_uas

Deployment  : https://finna-aprilia-tanamin.pws.cs.ui.ac.id/
Video Demo APP: https://youtu.be/vmqt4UavAFY
Video Promosi : https://youtu.be/1ORPNbajglM?si=2HmV9EMw1apEs1PA
Figma       : https://www.figma.com/design/j82eWWQCxSITsLjcN6qlyx/Proyek-UAS-PBP---Kelas-E---Kelompok-11?node-id=0-1&p=f&t=ugmV3UEY3Ot3DrgW-0

APK         : https://github.com/PBP-KEL-11/proyek_uas/releases/tag/Tanamin
