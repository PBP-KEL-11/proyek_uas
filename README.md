# Notes / Jurnal Tanamin (Mobile)

Modul Catatan & Jurnal Pribadi pada aplikasi mobile Tanamin berbasis Flutter. Modul ini memungkinkan pengguna mencatat perkembangan dan kejadian penting pada tanaman yang dimiliki, mulai dari menambahkan catatan, melihat detail, memperbarui informasi, hingga menghapus catatan. Data pada aplikasi mobile terhubung dengan backend Django melalui Django REST Framework sehingga perubahan yang dilakukan pengguna dapat tersinkronisasi dengan situs web Tanamin.

**Penanggung jawab modul:** Rebeccaniaga Napitupulu (2506598394)

# Fitur

- Menampilkan daftar catatan tanaman yang diambil langsung dari API Django REST Framework.
- Menampilkan informasi catatan berupa judul, nama tanaman, kategori, status, metode tanam, tanggal tanam, lokasi, isi catatan, dan foto.
- Menambahkan catatan baru melalui halaman form.
- Melihat detail catatan tanaman.
- Mengedit informasi catatan yang sudah dibuat.
- Menghapus catatan dengan konfirmasi sebelum penghapusan.
- Memilih kategori tanaman, yaitu Sayur, Bumbu Dapur, Herbal, Bunga, Buah, dan Lainnya.
- Memilih status pertumbuhan tanaman melalui dropdown, yaitu Planned, Seeded, Growing, Harvesting, dan Done.
- Memilih metode tanam melalui dropdown, yaitu Indoor Start, Direct Sow, dan Transplant.
- Memilih tanggal tanam menggunakan date picker.
- Mengunggah foto tanaman dari perangkat dengan format JPG/PNG dan batas ukuran maksimal 2 MB.
- Menampilkan foto asli yang tersimpan pada server Django.
- Pencarian catatan berdasarkan judul, nama tanaman, atau lokasi.
- Filter catatan berdasarkan kategori tanaman.
- Menampilkan kondisi loading, data kosong, dan pesan error ketika pengambilan data dari server.
- Menggunakan Material Design dengan navigasi antarhalaman melalui bottom navigation.
- Menyinkronkan perubahan data antara aplikasi mobile Flutter dan situs web Tanamin melalui backend Django.

# Progress Mingguan

## Progress Minggu 1 — Perancangan Modul dan Persiapan Struktur Flutter

- Menentukan ruang lingkup modul Notes yang akan dikembangkan pada aplikasi mobile berdasarkan fitur Journal Notes yang sudah dibuat pada Proyek Tengah Semester.
- Mempelajari kembali struktur model Note pada Django, termasuk atribut yang digunakan untuk menyimpan informasi catatan tanaman.
- Memeriksa endpoint Django REST Framework yang tersedia untuk mendukung proses pengambilan dan pengelolaan data catatan.
- Menyusun rancangan tampilan aplikasi mobile melalui Figma dengan menyesuaikan identitas visual Tanamin dari versi website dan referensi desain aplikasi kelompok.
- Menentukan penggunaan Material Design sebagai pendekatan komponen antarmuka aplikasi.
- Menyiapkan struktur folder Flutter untuk memisahkan halaman, model data, layanan API, dan komponen tampilan agar kode lebih mudah dikelola.
- Menyiapkan model data Note pada Dart sebagai representasi data JSON yang diterima dari backend Django.

## Progress Minggu 2 — Implementasi Tampilan dan Form Catatan

- Mengimplementasikan halaman utama Journal Notes menggunakan Flutter dengan komponen Scaffold, AppBar, Card, ListView, dan widget pendukung lainnya.
- Membuat tampilan daftar catatan tanaman dengan informasi judul, nama tanaman, kategori, status pertumbuhan, tanggal tanam, metode tanam, lokasi, deskripsi, dan foto.
- Membuat halaman tambah dan edit catatan menggunakan TextFormField, dropdown, date picker, serta komponen input lainnya.
- Menambahkan pilihan kategori tanaman, status pertumbuhan (Planned, Seeded, Growing, Harvesting, Done), dan metode tanam (Indoor Start, Direct Sow, Transplant).
- Mengimplementasikan fitur pemilihan foto menggunakan image_picker agar pengguna dapat mengambil gambar dari perangkat.
- Menambahkan validasi input pada form untuk memastikan data yang diperlukan sudah diisi sebelum dikirimkan.
- Menambahkan fitur pencarian berdasarkan judul, nama tanaman, dan lokasi, serta filter berdasarkan kategori.
- Menyesuaikan tampilan dengan color palette Tanamin, penggunaan font Poppins, rounded card, jarak antarkomponen, dan ukuran elemen agar lebih nyaman digunakan pada layar mobile.

## Progress Minggu 3 — Integrasi Flutter dengan Django REST Framework

- Mengintegrasikan halaman Journal Notes dengan backend Django menggunakan mekanisme HTTP request secara asynchronous.
- Mengimplementasikan layanan NotesApi untuk memisahkan proses komunikasi dengan server dari kode tampilan aplikasi.
- Menghubungkan proses pengambilan daftar catatan menggunakan HTTP GET dan menampilkan respons JSON ke dalam widget Flutter.
- Mengimplementasikan proses penambahan catatan menggunakan HTTP POST dengan pengiriman data form dan foto melalui multipart request.
- Mengimplementasikan proses pembaruan catatan menggunakan HTTP PUT/PATCH serta penghapusan catatan menggunakan HTTP DELETE.
- Menyesuaikan proses autentikasi menggunakan session cookie agar permintaan dari aplikasi mobile dapat dikenali oleh Django sebagai pengguna yang sedang login.
- Memperbaiki proses komunikasi antara Flutter dan Django, termasuk penyesuaian konfigurasi alamat API, pengelolaan session cookie, CSRF, dan CORS selama pengembangan melalui Flutter Web.
- Melakukan pengujian awal untuk memastikan data catatan yang ditambahkan atau diperbarui melalui Flutter tersimpan pada database Django.
- Memastikan foto yang diunggah melalui aplikasi dapat ditampilkan kembali melalui URL gambar yang disediakan oleh backend.

## Progress Minggu 4 — Pengujian, Penyempurnaan UI, dan Integrasi Aplikasi Kelompok

- Melakukan pengujian fungsional terhadap proses Create, Read, Update, dan Delete (CRUD) pada modul Journal Notes.
- Memastikan perubahan catatan melalui aplikasi Flutter juga terlihat pada situs web Tanamin, begitu pula sebaliknya setelah data dimuat kembali.
- Memeriksa kembali proses pengunggahan, penampilan, dan penggantian foto tanaman agar gambar yang ditampilkan sesuai dengan file yang dipilih pengguna.
- Memperbaiki tampilan halaman daftar catatan dan form tambah/edit agar lebih konsisten dengan rancangan Figma.
- Menyempurnakan tampilan filter kategori agar teks tidak terpotong pada ukuran layar mobile.
- Menyesuaikan format tanggal agar lebih mudah dibaca serta merapikan jarak, ukuran teks, warna, dan background pada setiap bagian form.
- Menyesuaikan tampilan dropdown status dan metode tanam menggunakan bottom sheet dengan indikator pilihan aktif dan ikon yang sesuai.
- Mengintegrasikan halaman Journal Notes dengan bottom navigation aplikasi kelompok yang terdiri dari Home, Journal, Schedule, Plants, dan Greentrack.
- Menyesuaikan kode navigasi agar modul Notes tetap terintegrasi dengan halaman milik anggota kelompok lainnya tanpa menghilangkan fungsi autentikasi.
- Melakukan penggabungan perubahan kode dengan branch terbaru kelompok melalui Git, termasuk menyelesaikan konflik pada file konfigurasi Flutter dan dependencies.
- Mengintegrasikan perubahan backend dari anggota kelompok lainnya, termasuk endpoint katalog tanaman dan modul jadwal, dengan tetap mempertahankan fungsionalitas API Notes.
- Melakukan pengecekan menggunakan Flutter Analyze dan Django System Check serta pengujian ulang aplikasi melalui browser Chrome.
- Menyiapkan perubahan kode modul untuk diunggah ke repository GitHub kelompok.

# Pengujian Modul

Pengujian dilakukan secara bertahap untuk memastikan setiap fungsi pada modul Notes berjalan sesuai kebutuhan.

- Pengujian pengambilan data catatan dari endpoint Django.
- Pengujian penambahan catatan baru dan penyimpanan data ke database.
- Pengujian tampilan detail catatan.
- Pengujian perubahan informasi catatan.
- Pengujian penghapusan catatan.
- Pengujian pencarian dan filter kategori.
- Pengujian pemilihan status, metode tanam, dan tanggal tanam.
- Pengujian pengunggahan dan penampilan foto tanaman.
- Pengujian sinkronisasi perubahan data antara Flutter dan situs web Django.
- Pengujian tampilan responsif menggunakan Chrome pada ukuran viewport Android Compact 412 × 917 piksel.

# AI Disclosure

Saya menggunakan AI sebagai alat bantu selama proses pengembangan modul Notes, terutama untuk memahami integrasi antara Flutter dan Django REST Framework, menyusun struktur kode, membantu implementasi widget, serta mengidentifikasi penyebab error ketika aplikasi berkomunikasi dengan backend.

AI juga membantu memberikan gambaran awal mengenai penggunaan asynchronous request, pengolahan respons JSON, pengelolaan session cookie, serta penyusunan komponen antarmuka seperti form, dropdown, date picker, dan tampilan daftar catatan. Dalam proses integrasi, AI digunakan untuk membantu memahami konfigurasi CORS dan CSRF serta menyelesaikan permasalahan yang muncul selama pengujian aplikasi.

Beberapa penyesuaian tetap saya lakukan sendiri berdasarkan struktur proyek kelompok dan hasil pengujian. Saya menyesuaikan tampilan Journal Notes agar tetap mengikuti desain website Tanamin dan rancangan Figma, termasuk pengaturan warna, ukuran teks, card, filter kategori, serta bottom navigation yang digunakan bersama oleh seluruh anggota kelompok.Saya juga melakukan pengujian secara langsung melalui browser untuk memastikan proses login, pengambilan data, penambahan, pengeditan, penghapusan, dan sinkronisasi catatan berjalan sesuai harapan. Selama proses penggabungan kode dengan anggota kelompok, saya turut melakukan pemeriksaan dan penyesuaian agar perubahan pada modul Notes tidak mengganggu modul lainnya.Secara keseluruhan, AI digunakan sebagai pendamping dalam memahami dan mengembangkan implementasi awal, sedangkan penyesuaian kode, pengujian fungsional, serta keputusan akhir mengenai tampilan dan integrasi modul dilakukan berdasarkan kebutuhan proyek dan hasil pengujian yang saya lakukan.

# Referensi
- Django REST Framework: https://www.django-rest-framework.org/
- Flutter Documentation: https://docs.flutter.dev/
- Flutter Navigation and Routing: https://docs.flutter.dev/ui/navigation
- Flutter Networking: https://docs.flutter.dev/cookbook/networking
- Tutorial 07: Django REST Framework.
- Tutorial 09: Flutter Navigation, Layouts, Forms, and Input Elements.
- Tutorial 10: Flutter Backend Integration, Authentication, and CI/CD.