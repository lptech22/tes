# RepoKu

Kelola repo GitHub langsung dari Termux, lewat menu. by LP Tech

## Instalasi

Salin satu baris ini ke Termux:

```bash
curl -fsSL https://raw.githubusercontent.com/lptech22/repoku/main/repoku.sh -o r.sh && bash r.sh && rm r.sh
```

Setelah selesai, ketik:

```bash
repoku
```

Untuk langsung membuka satu repo:

```bash
repoku nama-repo
```

Agar bisa upload dari memori HP dan clone ke folder Download, jalankan sekali:

```bash
termux-setup-storage
```

## Fitur

- Login GitHub dengan kode perangkat
- Daftar (privat dulu, lalu publik), buat, clone, dan hapus repo
- Ubah repo publik ke privat dan sebaliknya
- Jelajahi folder, lengkap dengan waktu perubahan terakhir
- Edit dan hapus file, buat folder
- Upload satu file, beberapa file dan folder sekaligus, atau semua isi folder
- Update langsung dari menu

## Tombol

| Tombol | Fungsi |
|---|---|
| ↑ ↓ | Pilih |
| Enter | Buka |
| Esc | Kembali / batal |
| HOME | Ke halaman awal |
| Ctrl+O, Enter, Ctrl+X | Simpan dan keluar dari editor |

## Update

Pilih menu **Update**. Jika gagal, ulangi perintah instalasi.

## Uninstall

Pilih menu **Uninstall**. Repo hasil clone, login GitHub, dan paket tidak dihapus. Untuk logout, pilih **Logout** dulu.
