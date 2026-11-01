# FS Clock

Jam layar penuh untuk tablet dan HP: jam, stopwatch, timer, dan alarm, dengan banyak tema. Bisa dipakai offline setelah sekali dibuka saat online.

Versi: 2.2.5 | Developer: LP Tech

## Cara pakai
1. Buka halaman di browser tablet atau HP (Chrome direkomendasikan).
2. Ketuk layar untuk memunculkan menu kanan (mode) dan kiri (kontrol stopwatch/timer).
3. Ketuk ikon roda gigi untuk pengaturan. Tab: Tampilan, Huruf, Warna, Posisi, Tentang.
4. Ketuk ikon layar penuh, lalu putar tablet ke landscape.
5. Timer: ketuk angka saat mode timer untuk mengatur waktu.
6. Alarm: di tab Tampilan, ketuk "+ Tambah alarm". Atur jam, nyalakan atau matikan, atau hapus.
7. Bingkai: di tab Warna atur warna, transparansi, lebar, dan tinggi. Di tab Posisi geser jam dan bingkai dengan tombol + dan −. Tahan tombol untuk mengulang.
8. Hapus atau reset: tombol berubah menjadi "Yakin?". Tekan sekali lagi untuk konfirmasi. Tidak ditekan lagi dalam 4 detik, batal otomatis.

## Mode offline
- Buka aplikasi sekali saat tersambung internet. Browser menyimpan semuanya di cache.
- Setelah itu aplikasi bisa dibuka tanpa internet.
- Cek status di tab Tentang: "Aktif, bisa dipakai offline".

## Pasang sebagai aplikasi (PWA)
- Di Chrome, pilih "Tambahkan ke layar utama" atau "Instal aplikasi". Ikon jam dengan dokumen akan muncul di layar utama.
- Aplikasi dibuka layar penuh, tanpa bilah alamat.

## File
- index.html: seluruh aplikasi
- sw.js: service worker untuk mode offline (harus berada di folder yang sama dengan index.html)
- manifest.json: nama, ikon, dan mode layar penuh untuk pemasangan sebagai aplikasi
- icons/: ikon 192, 512, maskable 512, dan apple-touch-icon
- PROJECT.md: catatan proyek dan keputusan
- README.md: panduan ini

## Checklist uji tahap 2
Tandai setiap poin di tablet dan HP. Balas `lolos` atau `gagal: <gejala>`.

- [ ] Buka halaman online, tab Tentang menampilkan "Aktif, bisa dipakai offline" setelah beberapa detik
- [ ] Matikan Wi-Fi/data, tutup, buka ulang: halaman tetap tampil dan jam berjalan
- [ ] Jam, stopwatch, dan timer berjalan (uji 10 detik)
- [ ] Dropdown muncul langsung di bawah baris, dan membuka serta menutup dengan perlahan
- [ ] Indikator tab bergerak cepat dan kenyal
- [ ] Animasi buka dan tutup pengaturan halus, tidak patah-patah, terutama di tema Kaca cair
- [ ] Tema Kaca cair tampil seperti gambar referensi (latar biru, angka gradasi putih-biru)
- [ ] Bingkai kaca mengisi area jam. Warna, transparansi, lebar, dan tinggi berubah saat diatur
- [ ] Tombol + dan − pada lebar, tinggi, dan geser (jam dan bingkai) berfungsi, termasuk saat ditahan
- [ ] Bingkai bisa digeser tanpa menggerakkan angka jam
- [ ] Hapus alarm, hapus gambar latar, dan reset memunculkan "Yakin?" dan baru bekerja setelah ditekan lagi
- [ ] Hapus alarm: tombol sejajar dengan toggle, dan panel pengaturan tetap terbuka
- [ ] Ukuran 50 sampai 300% berfungsi
- [ ] Font iOS Lockscreen tampil tipis seperti gambar
- [ ] Font Arab tampil saat dipilih (setelah sekali online)
- [ ] Layar tetap menyala aktif saat opsi diaktifkan
- [ ] Redup malam: lapisan gelap muncul pada jam yang diatur
- [ ] Bisa menambah beberapa alarm, mengubah jam, menyalakan dan mematikan, serta menghapus
- [ ] Alarm berbunyi dan bergetar pada waktu yang diatur (setelah pernah mengetuk layar)
- [ ] Ikon baru (jam dengan dokumen) tampil di layar utama setelah dipasang
- [ ] Ikon FS Clock di beranda langsung terbuka dengan satu ketukan, tanpa bilah alamat
- [ ] Tab Tentang menampilkan versi 2.2.5 dan developer LP Tech
- [ ] Mode landscape dan tombol layar penuh berfungsi

## Riwayat versi
- 2.2.5: start_url dan scope manifest diubah ke `/` agar ikon beranda langsung membuka aplikasi. Penyimpanan offline berjalan otomatis saat dibuka online, tanpa tombol
- 2.2.4: ikon aplikasi baru (jam dengan dokumen), manifest.json dan ikon PWA, cache offline memuat ikon
- 2.2.3: tombol hapus alarm sejajar dengan toggle, panel pengaturan tidak tertutup saat alarm dihapus
- 2.2.1: konfirmasi untuk hapus dan reset, posisi jam dengan tombol + dan − (tanpa slider), blur dihapus dan diganti transparansi
- 2.2.0: alarm banyak (tambah dan hapus), bingkai dengan lebar, tinggi, dan posisi (+/−, tanpa batas), blur dinonaktifkan saat animasi panel, angka hanya diperbarui saat berubah
- 2.1.0: tab Tentang, bingkai berwarna dengan transparansi, tema kaca cair sesuai gambar, animasi tab dan dropdown diperbaiki, layar tetap menyala, redup malam, alarm jam, mode offline
- 1.0.0 (tahap 1): versi awal, belum diuji di perangkat
