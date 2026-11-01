# FS Clock (Jam, Stopwatch & Timer)

Repo: belum dibuat | Jenis: web statis (index.html + sw.js + manifest.json)
Versi: 2.2.5 | Developer: LP Tech
Tujuan: halaman jam layar penuh landscape dengan stopwatch, timer, alarm, dan banyak tema. Dipakai offline. Dibungkus menjadi APK lewat PWABuilder.

## Stack
- Editor/alur: Acode di tablet, commit via belum ditentukan
- Hosting: Vercel (direncanakan; bisa juga Cloudflare Pages), URL: belum ada. Perlu HTTPS agar PWA dan PWABuilder berfungsi
- Offline: service worker (sw.js) menyimpan index.html, manifest, ikon, dan font Google setelah dibuka sekali saat online
- Pemasangan: manifest.json (layar penuh, landscape, ikon 192, 512, maskable 512) dan apple-touch-icon
- Data: pengaturan di localStorage (kunci jam6)
- Media: gambar latar disimpan sebagai data URL di localStorage
- Variabel/secret: tidak ada

## Keputusan terkunci
- Inti aplikasi satu file index.html tanpa framework, CSS dan JS di dalamnya
- Tambahan sw.js (wajib, karena service worker harus berupa file terpisah) dan manifest.json (untuk PWA). Mengubah aturan "satu file" sebelumnya
- Setiap rilis: naikkan APP_VER di index.html dan CACHE di sw.js bersamaan
- Font tidak disematkan sebagai base64. Diambil dari Google Fonts lalu disimpan di cache service worker, sehingga butuh satu kali koneksi
- Font Arab: semua pilihan dimuat saat pertama kali online, lalu bisa dipakai offline. Mengganti font Arab baru bisa dilakukan saat online
- Gaya UI: kaca transparan ala iOS 26 tanpa blur (blur dihapus demi kelancaran). Menu di kanan (mode dan pengaturan), kontrol stopwatch/timer di kiri
- Menu auto-hide 10 detik, muncul dengan ketuk layar
- Popup Atur Timer di tengah dengan latar gelap pekat. Dropdown muncul langsung di bawah baris dan membuka serta menutup perlahan. Color picker juga inline
- Pengaturan dibagi lima tab: Tampilan, Huruf, Warna, Posisi, Tentang
- Indikator tab kenyal dan cepat (0,45 detik). Animasi lain lambat dan halus
- Bingkai: lapisan terpisah di belakang angka (pseudo-element). Isian warna dan transparansi bisa diatur. Lebar dan tinggi bingkai diatur dengan tombol + dan − tanpa batas
- Jam dan bingkai bisa digeser terpisah, semua dengan tombol + dan − (tanpa slider)
- Setiap aksi hapus atau reset butuh konfirmasi: tombol berubah menjadi "Yakin hapus?" dan kembali normal setelah 4 detik, atau saat ditekan kedua kali untuk konfirmasi
- Tema kaca cair mengacu pada gambar: latar biru, angka gradasi putih-biru, bingkai kaca, font iOS Lockscreen (Inter tipis)
- Memilih tema juga mengatur latar, bingkai, dan font (preset)
- Font Arab memicu angka Arab-Hindi dan tanggal Pegon
- Redup malam: lapisan hitam transparan pada jam yang ditentukan
- Alarm: daftar alarm harian, bisa tambah, hapus (dengan konfirmasi), dan dinyalakan atau dimatikan satu per satu
- Layar tetap menyala memakai Screen Wake Lock. Dukungan bergantung pada browser tablet
- Ikon aplikasi: jam dengan dokumen (icons/), latar hitam dibuang dan dibuat transparan di sudut
- Manifest: start_url dan scope `/` (sebelumnya `./index.html`, menyebabkan ikon beranda harus diketuk berulang di Vercel)
- Penyimpanan offline otomatis saat halaman dibuka online. Tidak ada tombol manual
- Alarm di web hanya berbunyi saat aplikasi terbuka. Alarm di latar belakang butuh aplikasi native

## Fitur
| Fitur | Status | Tahap |
|---|---|---|
| Jam real-time (12/24 jam, detik, tanggal) | belum diuji | 1 |
| Stopwatch dengan putaran | belum diuji | 1 |
| Timer hitung mundur, popup atur | belum diuji | 1 |
| 10 tema | belum diuji | 1 |
| Font: Umum, Digital, Arab (11 pilihan), iOS Lockscreen | belum diuji | 1 |
| Warna jam dan latar, gradasi 5 mode, color picker inline | belum diuji | 1 |
| Gambar latar (unggah, hapus dengan konfirmasi, tetap jalan offline) | belum diuji | 1 |
| Ukuran 50 sampai 300%, reset dengan konfirmasi | belum diuji | 1 |
| Posisi jam dan bingkai dengan tombol + dan − | belum diuji | 2 |
| Bingkai: warna, transparansi, lebar dan tinggi (+/−) | belum diuji | 2 |
| Konfirmasi hapus dan reset | belum diuji | 2 |
| Panel pengaturan 5 tab | belum diuji | 2 |
| Tema kaca cair sesuai gambar (tanpa blur) | belum diuji | 2 |
| Animasi tab kenyal, dropdown lambat | belum diuji | 2 |
| Layar tetap menyala | belum diuji | 2 |
| Redup malam | belum diuji | 2 |
| Alarm harian, banyak alarm (hapus sejajar toggle, panel tetap terbuka) | belum diuji | 2 |
| Mode offline (service worker) | belum diuji | 2 |
| Tab Tentang (versi 2.2.5, LP Tech) | belum diuji | 2 |
| Ikon baru dan pemasangan PWA (manifest.json) | belum diuji | 2 |
| Pembungkus APK lewat PWABuilder | belum dikerjakan | 3 |

## Tahap
- Tahap 0 Fondasi (repo GitHub, deploy hello di Vercel atau Cloudflare Pages): rencana
- Tahap 1 Versi awal index.html: ditulis, belum diuji di perangkat asli
- Tahap 2 Versi 2.2.5: ditulis (index.html, sw.js, manifest.json, icons/, PROJECT.md, README.md), belum diuji
- Tahap 3 Deploy ke HTTPS (Vercel), lalu bungkus APK lewat PWABuilder: rencana

## Posisi sekarang
Tahap 2 versi 2.2.5 ditulis. Manifest memakai start_url `/`. Penyimpanan offline otomatis. Menunggu pengujian di tablet dan HP dengan checklist di README.md. Belum ada `lolos`.

## Masalah terbuka
- Belum diuji di tablet atau HP asli. Kelancaran animasi belum terbukti
- Tanpa blur, panel dan menu lebih pekat dari sebelumnya. Warna latar di belakangnya tidak terlihat sekabur versi sebelumnya
- Bayangan (drop-shadow) pada angka tema kaca cair masih ada. Kandidat untuk dihapus jika masih terasa berat
- Font Google butuh internet saat kunjungan pertama. Font yang belum pernah dibuka belum tersimpan
- Update versi baru hanya terlihat setelah cache lama diganti (APP_VER dan CACHE harus dinaikkan)
- Font Pegon: beberapa font Arab tidak punya huruf Pegon (ڠ ڤ ڬ ڽ) dan akan memakai cadangan
- Gradasi jam belum berlaku di tema Seven-segment dan Analog
- Ukuran di atas 150% bisa memotong jam di layar kecil
- Bunyi alarm butuh satu ketukan layar setelah halaman dibuka
- Lebar, tinggi, dan posisi bingkai tidak punya batas. Nilai yang terlalu besar bisa keluar dari layar
- Ikon maskable memakai latar gelap (18,19,22); sesuaikan jika tidak cocok dengan warna tema
- Deploy ke Vercel belum dilakukan. Paket Hobby Vercel ditujukan untuk pemakaian non-komersial; cek ketentuannya jika dipakai untuk LP Tech Store
