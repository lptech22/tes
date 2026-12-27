#!/data/data/com.termux/files/usr/bin/bash
# RepoKu v1.23 by LP Tech
VERSI="v1.23"
URL="https://github.com/login/device"
SUMBER_UPDATE="https://raw.githubusercontent.com/lptech22/repoku/main/repoku.sh"

pasang() {
  [ -n "$PREFIX" ] || { echo "Jalankan di Termux."; exit 1; }
  echo "Memasang RepoKu $VERSI..."
  local p kurang=()
  for p in git gh gum nano curl; do command -v "$p" >/dev/null || kurang+=("$p"); done
  if [ ${#kurang[@]} -gt 0 ]; then
    pkg install -y "${kurang[@]}" || { echo "Gagal. Jalankan: pkg update"; exit 1; }
  fi
  cp "$0" "$PREFIX/bin/repoku" && chmod +x "$PREFIX/bin/repoku" || exit 1
  echo "Selesai. Ketik: repoku"
}

sudah_login() { gh auth token -h github.com >/dev/null 2>&1; }
ambil_nama()  { NAMA=""; if sudah_login; then NAMA=$(muat "Memeriksa akun..." gh api user -q .login 2>/dev/null) || NAMA=""; fi; }

# ---- animasi loading ----
PUTARAN=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
bingkai() { printf '\r%s %s' "${PUTARAN[$1 % 10]}" "$2" >/dev/tty; }  # nomor, teks
putar() {  # teks, pid
  local i=0
  while kill -0 "$2" 2>/dev/null; do bingkai $((i++)) "$1"; sleep 0.1; done
  printf '\r\e[K' >/dev/tty
  wait "$2"
}
muat() {  # teks, perintah...
  local teks=$1; shift
  "$@" &
  putar "$teks" $!
}
ok()    { gum style --foreground 114 "✓ $*"; }
gagal() { gum style --foreground 203 "✗ $*"; }
info()  { gum style --foreground 220 "! $*"; }
export GUM_INPUT_CURSOR_FOREGROUND=212 GUM_CONFIRM_SELECTED_BACKGROUND=212
kotak() { gum style --border rounded --border-foreground 212 --padding "0 2" "$@"; }
pulang() { clear; exec "$0"; }  # ke halaman awal
cek_home() {  # dipanggil setelah Esc; sisa urutan tombol di SISA
  local ekor=""
  SISA=""; read -rsn2 -t 0.05 SISA </dev/tty
  [[ $SISA == "[1" || $SISA == "[7" ]] && { read -rsn1 -t 0.05 ekor </dev/tty; SISA+=$ekor; }
  case "$SISA" in "[H"|OH|"[1~"|"[7~") pulang ;; esac
}
jeda() {
  local k
  echo; printf 'Enter untuk kembali'
  while IFS= read -rsn1 k </dev/tty; do
    [ -z "$k" ] && break
    [[ $k == $'\e' ]] && cek_home
  done
  echo
}

tengah() {  # teks, lebar, warna
  local pad=$(( ($2 - ${#1}) / 2 ))
  [ $pad -gt 0 ] || pad=0
  printf '%*s\e[%sm%s\e[0m\n' "$pad" "" "$3" "$1"
}

kepala() {
  clear
  local akun="○ Belum login" warna="1;38;5;220" lebar garis
  sudah_login && akun="● ${NAMA:-Login (offline)}" warna="1;38;5;51"
  lebar=$(stty size 2>/dev/null </dev/tty | cut -d' ' -f2)
  [[ $lebar =~ ^[1-9][0-9]*$ ]] || lebar=40
  printf -v garis '%*s' "$lebar" ""
  garis=${garis// /━}
  printf '\e[38;5;212m%s\e[0m\n' "$garis"
  tengah "RepoKu $VERSI" "$lebar" "1"
  tengah "by LP Tech" "$lebar" "38;5;245"
  tengah "$akun" "$lebar" "$warna"
  printf '\e[38;5;212m%s\e[0m\n' "$garis"
}

alur_kode() {  # argumen: perintah gh auth
  local log pid kode="" i batal=0 hasil
  log=$(mktemp) || return
  kepala
  # pasang gh sebagai penyimpan login git, supaya tidak ditanya lagi
  gh auth setup-git -h github.com -f >/dev/null 2>&1
  GH_BROWSER=true gh "$@" </dev/null >"$log" 2>&1 &
  pid=$!
  trap 'batal=1; kill $pid 2>/dev/null' INT
  for i in {1..300}; do
    kode=$(grep -oE '\b[A-Z0-9]{4}-[A-Z0-9]{4}\b' "$log" | head -n1)
    [ -n "$kode" ] && break
    kill -0 $pid 2>/dev/null || break
    bingkai "$i" "Mengambil kode..."
    sleep 0.1
  done
  printf '\r\e[K' >/dev/tty
  if [ -n "$kode" ] && [ $batal = 0 ]; then
    kepala
    kotak "Kode:  $kode"
    echo
    echo "1. Salin kode (tekan lama)"
    echo "2. Enter, browser terbuka"
    echo "3. Tempel kode, pilih Authorize"
    echo
    read -rp "Tekan Enter untuk melanjutkan " _
    if [ $batal = 0 ]; then
      termux-open-url "$URL" 2>/dev/null || echo "Buka: $URL"
    fi
  else
    kill $pid 2>/dev/null
  fi
  putar "Menunggu... (Ctrl+C batal)" $pid; hasil=$?
  trap - INT
  echo
  if [ $hasil != 0 ]; then
    if [ $batal = 1 ]; then gagal "Dibatalkan"; else gagal "Gagal"; tail -n 2 "$log"; fi
  fi
  rm -f "$log"
  [ $hasil = 0 ]
}

masuk() {
  if alur_kode auth login -h github.com -p https -w && sudah_login; then
    ambil_nama; ok "Login berhasil"
  fi
  jeda
}

daftar_repo() {
  local data pilih
  while true; do
    kepala
    data=$(muat "Memuat daftar repo..." gh repo list --limit 200 --json name,visibility -q 'sort_by(.visibility != "PRIVATE") | .[] | "\(.name)  [\(.visibility | ascii_downcase)]"') || { gagal "Gagal memuat (cek internet)"; jeda; return; }
    kepala
    [ -n "$data" ] || { echo "Belum ada repo."; jeda; return; }
    local daftar privat; mapfile -t daftar <<<"$data"
    privat=$(grep -c '\[private\]$' <<<"$data")
    menu "Repo: ${#daftar[@]} ($privat privat, $((${#daftar[@]} - privat)) publik)" "${daftar[@]}" "← Kembali" || return
    pilih=$PILIH
    [ "$pilih" = "← Kembali" ] && return
    menu_repo "${pilih%% *}"
  done
}

# ---- file di repo ----
siap_repo() {  # salinan kerja terbaru di folder sementara
  butuh_nama || return 1
  DIR="$HOME/.cache/repoku/$1"
  rm -rf "$DIR"; mkdir -p "${DIR%/*}"
  muat "Memuat repo..." gh repo clone "$NAMA/$1" "$DIR" -- -q --filter=blob:none >/dev/null 2>&1 || { gagal "Gagal memuat repo"; jeda; return 1; }
  local id; id=$(muat "Menyiapkan..." gh api user -q .id 2>/dev/null)
  git -C "$DIR" config user.name "$NAMA"
  git -C "$DIR" config user.email "${id:+$id+}$NAMA@users.noreply.github.com"
}

kirim() {  # pesan commit
  muat "Menyiapkan file..." git -C "$DIR" add -A
  if git -C "$DIR" diff --cached --quiet; then
    info "Tidak ada perubahan"
  elif git -C "$DIR" commit -qm "$1" && muat "Mengirim ke GitHub..." git -C "$DIR" push -q origin HEAD; then
    ok "Terkirim ke GitHub"
  else
    gagal "Gagal mengirim"
  fi
  jeda
}

pilih_sumber() {  # hasil di array SUMBER
  local di="$HOME" p n teks lebar isi layar i ITEM LABEL TAMPIL POS AWAL BUKA
  local mode="" terakhir="" jumlah kuning=$'\e[1;38;5;220m' polos=$'\e[0m'
  local -A tandai=()
  [ -d "$HOME/storage/shared" ] && di="$HOME/storage/shared"
  layar=$(kepala)  # disimpan agar layar tidak lambat saat menandai file
  while true; do
    printf '%s\n' "$layar"
    lebar=$(stty size 2>/dev/null </dev/tty | cut -d' ' -f2)
    [[ $lebar =~ ^[1-9][0-9]*$ ]] || lebar=40
    ITEM=("✕ Batal" "[Upload semua isi folder ini]" "[Pilih beberapa file]")
    LABEL=("${ITEM[@]}"); TAMPIL=("${ITEM[@]}")
    if [ -n "$mode" ]; then
      jumlah=0
      for n in "${tandai[@]}"; do [ -n "$n" ] && ((jumlah++)); done
      LABEL[2]="${ITEM[2]}  (→ buka)"
      TAMPIL[2]=$kuning${LABEL[2]}$polos
      ITEM+=("[Upload]"); LABEL+=("[Upload $jumlah item]"); TAMPIL+=("[Upload $jumlah item]")
    fi
    ITEM+=("../"); LABEL+=("../"); TAMPIL+=("../")
    isi=$(ls -1p "$di" 2>/dev/null | sort -f)
    while IFS= read -r n; do  # folder dulu, lalu file
      [ -n "$n" ] || continue
      teks=$n
      [ -n "${tandai[$n]}" ] && teks="✓ $n"
      ((${#teks} > lebar - 3)) && teks="${teks:0:lebar/2}…${teks: -(lebar - lebar/2 - 4)}"
      ITEM+=("$n"); LABEL+=("$teks")
      if [ -n "${tandai[$n]}" ]; then teks=$kuning$teks$polos
      elif [[ $n == */ ]]; then teks=$'\e[1;38;5;39m'$teks$polos; fi
      TAMPIL+=("$teks")
    done < <(grep '/$' <<<"$isi"; grep -v '/$' <<<"$isi")
    AWAL=0  # kursor tetap di pilihan sebelumnya
    for i in "${!ITEM[@]}"; do [ "${ITEM[i]}" = "$terakhir" ] && AWAL=$i; done
    BUKA=""
    pilih_isi "$di" || return 1
    p=${ITEM[POS]}; terakhir=$p
    if [ -n "$BUKA" ]; then  # panah kanan hanya untuk membuka folder
      [[ $p == */ ]] && { di="$di/${p%/}"; tandai=(); }
      continue
    fi
    case "$p" in
      "✕ Batal") return 1 ;;
      "[Upload semua isi folder ini]")
        mapfile -t SUMBER < <(find "$di/" -mindepth 1 -maxdepth 1 ! -name .git | sed 's|//|/|' | sort)
        [ ${#SUMBER[@]} -gt 0 ] && return 0
        info "Folder ini kosong"; sleep 1 ;;
      "[Pilih beberapa file]")
        if [ -n "$mode" ]; then mode=""; tandai=(); else mode=1; fi ;;
      "[Upload]")
        SUMBER=()
        for n in "${ITEM[@]}"; do [ -n "${tandai[$n]}" ] && SUMBER+=("$di/${n%/}"); done
        [ ${#SUMBER[@]} -gt 0 ] && return 0
        info "Belum ada yang ditandai"; sleep 1 ;;
      "../") di=$(dirname "$di"); tandai=() ;;
      *)
        if [ -z "$mode" ]; then
          [[ $p == */ ]] && { di="$di/${p%/}"; continue; }
          SUMBER=("$di/$p"); return 0
        fi
        if [ -n "${tandai[$p]}" ]; then tandai[$p]=""; else tandai[$p]=1; fi ;;
    esac
  done
}

daftar_timpa() {  # sumber, folder tujuan
  local induk f r
  induk=$(dirname "$1")
  find "$1" -name .git -prune -o -type f -print | while IFS= read -r f; do
    r=${f#"$induk"/}
    [ -e "$2/$r" ] && echo "  $r"
  done
}

semua_timpa() {  # folder tujuan
  local s
  for s in "${SUMBER[@]}"; do daftar_timpa "$s" "$1"; done
}

upload() {
  local tujuan nama
  pilih_sumber || return
  siap_repo "$1" || return
  local daftar; mapfile -t daftar < <(cd "$DIR" && find . -mindepth 1 -name .git -prune -o -type d -print | sed 's|^\./||' | sort)
  menu "Simpan ke folder" "/ (utama)" "${daftar[@]}" || return
  tujuan=$PILIH
  [ "$tujuan" = "/ (utama)" ] && tujuan="."
  if [ -n "$(muat "Memeriksa ukuran..." find "${SUMBER[@]}" -type f -size +100M 2>/dev/null | head -n1)" ]; then
    gagal "Ada file lebih dari 100 MB"; jeda; return
  fi
  local tanya="Upload" lama sembunyi
  sembunyi=$(printf '%s\n' "${SUMBER[@]##*/}" | grep '^\.')
  [ -z "$sembunyi" ] || info "File tersembunyi ikut: ${sembunyi//$'\n'/, }"
  lama=$(muat "Memeriksa file..." semua_timpa "$DIR/$tujuan")
  if [ -n "$lama" ]; then
    info "$(echo "$lama" | wc -l) file akan tertimpa:"
    echo "$lama" | head -n 8
    tanya="Timpa dan upload"
  fi
  if ((${#SUMBER[@]} > 1)); then nama="${#SUMBER[@]} item"; else nama=$(basename "${SUMBER[0]}"); fi
  gum confirm "$tanya $nama?" --affirmative "Ya" --negative "Tidak" || return
  muat "Menyalin file..." cp -r "${SUMBER[@]}" "$DIR/$tujuan/" || { gagal "Gagal menyalin"; jeda; return; }
  # buang .git bawaan folder yang diupload
  find "$DIR" -mindepth 2 -name .git -prune -exec rm -rf {} +
  kirim "Upload $nama"
}

buat_folder() {
  local f
  kepala
  f=$(gum input --header "Nama folder (kosong = batal)" --placeholder "assets/img") || return
  [ -n "$f" ] || return
  case "/$f/" in
    //*|*/../*|*/./*|*/.git/*) gagal "Nama tidak valid"; jeda; return ;;
  esac
  siap_repo "$1" || return
  if [ -e "$DIR/$f" ]; then gagal "Sudah ada"; jeda; return; fi
  mkdir -p "$DIR/$f" && touch "$DIR/$f/.gitkeep" && kirim "Buat folder $f"
}

naik() { di=${di%/}; [[ $di == */* ]] && di="${di%/*}/" || di=""; }  # folder induk

waktu_ubah() {  # folder; hasil: waktu<TAB>nama
  git -C "$DIR" -c core.quotePath=false log --format=@%ct --name-only --no-renames -- "${1:-.}" 2>/dev/null |
    awk -v d="$1" '/^@/ { t = substr($0, 2); next }
      NF { n = substr($0, length(d) + 1); i = index(n, "/"); if (i) n = substr(n, 1, i)
           if (t + 0 > m[n] + 0) m[n] = t }
      END { for (n in m) print m[n] "\t" n }'
}

lalu() {  # selisih detik
  if   (($1 < 60));       then echo "baru saja"
  elif (($1 < 3600));     then echo "$(($1 / 60)) mnt lalu"
  elif (($1 < 86400));    then echo "$(($1 / 3600)) jam lalu"
  elif (($1 < 2592000));  then echo "$(($1 / 86400)) hari lalu"
  elif (($1 < 31536000)); then echo "$(($1 / 2592000)) bln lalu"
  else echo "$(($1 / 31536000)) thn lalu"; fi
}

susun_isi() {  # folder; hasil di array NAMA_ISI, LABEL, TAMPIL
  local isi n t w teks baris lebar maks kiri sekarang
  local -A ubah=()
  while IFS=$'\t' read -r t n; do ubah["$n"]=$t; done < <(waktu_ubah "$1")
  lebar=$(stty size 2>/dev/null </dev/tty | cut -d' ' -f2)
  [[ $lebar =~ ^[1-9][0-9]*$ ]] || lebar=40
  ((lebar -= 3))  # ruang kursor gum
  printf -v sekarang '%(%s)T' -1
  isi=$(ls -1Ap "$DIR/$1" | grep -vx '\.git/' | sort -f)
  NAMA_ISI=("← Kembali"); LABEL=("${NAMA_ISI[@]}"); TAMPIL=("${NAMA_ISI[@]}")
  while IFS= read -r n; do
    [ -n "$n" ] || continue
    w=""; t=${ubah["$n"]}
    [ -n "$t" ] && w=$(lalu $((sekarang - t)))
    teks=$n; maks=$((lebar - ${#w} - 1))
    if ((${#teks} > maks && maks > 8)); then  # nama panjang: potong di tengah
      kiri=$((maks / 2)); teks="${n:0:kiri}…${n: -(maks - kiri - 1)}"
    fi
    printf -v baris '%*s' $((lebar - ${#teks} - ${#w} > 1 ? lebar - ${#teks} - ${#w} : 1)) ""
    NAMA_ISI+=("$n"); LABEL+=("$teks$baris$w")
    if [[ $n == */ ]]; then teks=$'\e[1;38;5;39m'$teks$'\e[0m'; fi
    TAMPIL+=("$teks$baris"$'\e[38;5;245m'"$w"$'\e[0m')
  done < <(grep '/$' <<<"$isi"; grep -v '/$' <<<"$isi")
}

# menu sendiri: baris di bawah kursor memakai warna kursor
pilih_isi() {  # judul; pakai LABEL dan TAMPIL; hasil: nomor di POS
  local n=${#LABEL[@]} tinggi=14 atas=0 i tombol SISA baris
  baris=$(stty size 2>/dev/null </dev/tty | cut -d' ' -f1)
  [[ $baris =~ ^[0-9]+$ ]] && ((baris - 8 < tinggi)) && tinggi=$((baris > 11 ? baris - 8 : 3))
  ((n < tinggi)) && tinggi=$n
  POS=${AWAL:-0}
  [ -z "$1" ] || printf '\e[1;38;5;46m%s\e[0m\n' "$1"
  while true; do
    ((POS < atas)) && atas=$POS
    ((POS >= atas + tinggi)) && atas=$((POS - tinggi + 1))
    printf '\e[?7l'  # baris panjang dipotong, tidak turun baris
    for ((i = atas; i < atas + tinggi; i++)); do
      if ((i == POS)); then printf '\e[38;5;212m> %s\e[0m\e[K\n' "${LABEL[i]}"
      else printf '  %s\e[K\n' "${TAMPIL[i]}"; fi
    done
    printf '\e[?7h'
    IFS= read -rsn1 tombol </dev/tty || return 1
    if [[ $tombol == $'\e' ]]; then
      cek_home
      case "$SISA" in
        "") return 1 ;;                                   # Esc
        "[A"|OA) tombol=k ;;
        "[B"|OB) tombol=j ;;
        "[C"|OC) tombol=l ;;
      esac
    fi
    case "$tombol" in
      "") return 0 ;;                                     # Enter
      k) POS=$(((POS - 1 + n) % n)) ;;
      j) POS=$(((POS + 1) % n)) ;;
      l) [ -n "$mode" ] && { BUKA=1; return 0; } ;;       # panah kanan
    esac
    printf '\e[%dA' "$tinggi"
  done
}

menu() {  # judul, pilihan...; hasil di PILIH
  local judul=$1; shift
  local LABEL=("$@") TAMPIL=("$@") POS AWAL=0
  PILIH=""
  pilih_isi "$judul" || return 1
  PILIH=${LABEL[POS]}
}

lihat_file() {
  local f aksi pesan di="" POS
  local NAMA_ISI LABEL TAMPIL
  siap_repo "$1" || return
  while true; do
    # folder bisa hilang setelah file terakhirnya dihapus
    while [ ! -d "$DIR/$di" ]; do naik; done
    kepala
    susun_isi "$di"
    if pilih_isi "$1/$di"; then f=${NAMA_ISI[POS]}; else f="← Kembali"; fi
    case "$f" in
      "← Kembali") [ -n "$di" ] || return; naik; continue ;;
      */) di="$di$f"; continue ;;
    esac
    f="$di$f"
    kepala; kotak "$f"
    menu "" "Edit" "Hapus" "← Kembali" || continue
    aksi=$PILIH
    case "$aksi" in
      Edit)
        if [ -s "$DIR/$f" ] && ! grep -Iq . "$DIR/$f"; then gagal "Bukan file teks"; jeda; continue; fi
        nano "$DIR/$f"
        git -C "$DIR" diff --quiet && continue
        pesan=$(gum input --header "Pesan commit" --value "Update $f") || pesan=""
        if [ -n "$pesan" ]; then kirim "$pesan"; fi
        siap_repo "$1" || return ;;
      Hapus)
        gum confirm "Hapus $f?" --affirmative "Ya" --negative "Tidak" || continue
        rm -f -- "$DIR/$f"; kirim "Hapus $f"
        siap_repo "$1" || return ;;
    esac
  done
}

ubah_visibilitas() {  # repo, tujuan: public|private
  local galat
  kepala
  if [ "$2" = public ]; then info "Kode dan riwayat commit $1 bisa dilihat siapa saja."
  else info "Bintang dan GitHub Pages $1 bisa hilang, link publik berhenti."; fi
  gum confirm "Ubah $1 ke $2?" --default=false --affirmative "Ya" --negative "Tidak" || return 1
  if galat=$(muat "Mengubah visibilitas..." gh repo edit "$NAMA/$1" --visibility "$2" --accept-visibility-change-consequences 2>&1); then
    ok "Repo $1 sekarang $2"; jeda; return 0
  fi
  gagal "$galat"; jeda; return 1
}

menu_repo() {
  local pilih vis ubah
  vis=$(muat "Memeriksa repo..." gh repo view "$NAMA/$1" --json visibility -q .visibility 2>/dev/null)
  while true; do
    case "$vis" in
      PUBLIC)  ubah="Ubah ke private" ;;
      PRIVATE) ubah="Ubah ke public" ;;
      *) ubah="" ;;
    esac
    kepala; kotak "$1${vis:+  [${vis,,}]}"
    menu "" "Lihat / edit file" "Upload" "Buat folder" "Clone ke HP" ${ubah:+"$ubah"} "Hapus repo" "← Kembali" || return
    pilih=$PILIH
    case "$pilih" in
      "Lihat / edit file") lihat_file "$1" ;;
      "Upload")      upload "$1" ;;
      "Buat folder") buat_folder "$1" ;;
      "Clone ke HP") clone_repo "$1" ;;
      "Ubah ke public")  ubah_visibilitas "$1" public && vis=PUBLIC ;;
      "Ubah ke private") ubah_visibilitas "$1" private && vis=PRIVATE ;;
      "Hapus repo")  hapus_repo "$1" && return ;;
      *) return ;;
    esac
  done
}

buat_repo() {
  local nama jenis opsi
  kepala
  nama=$(gum input --header "Nama repo (kosong = batal)" --placeholder "proyek-baru") || return
  [ -n "$nama" ] || return
  if ! [[ $nama =~ ^[A-Za-z0-9._-]+$ ]]; then
    gagal "Pakai huruf, angka, titik, - atau _"; jeda; return
  fi
  menu "" "Privat" "Publik" "✕ Batal" || return
  jenis=$PILIH
  case "$jenis" in
    Privat) opsi=--private ;;
    Publik) opsi=--public ;;
    *) return ;;
  esac
  if muat "Membuat repo..." gh repo create "$nama" $opsi --add-readme >/dev/null; then ok "Repo $nama dibuat"; else gagal "Gagal membuat repo"; fi
  jeda
}

clone_repo() {
  local induk="$HOME/RepoKu" tujuan
  [ -d "$HOME/storage/downloads" ] && induk="$HOME/storage/downloads/RepoKu"
  tujuan="$induk/$1"
  if [ -e "$tujuan" ]; then
    gagal "Folder sudah ada: $tujuan"
  elif mkdir -p "$induk" && muat "Mengunduh repo..." gh repo clone "$NAMA/$1" "$tujuan" -- -q; then
    # folder di memori HP perlu ditandai aman untuk git
    git config --global --add safe.directory "$tujuan"
    ok "Tersimpan di $tujuan"
  else
    gagal "Clone gagal"
  fi
  jeda
}

hapus_repo() {
  local ketik galat
  kepala; gagal "Hapus permanen: $1"
  ketik=$(gum input --header "Ketik nama repo untuk konfirmasi" --placeholder "$1") || return 1
  [ "$ketik" = "$1" ] || { gagal "Nama tidak cocok, batal"; jeda; return 1; }
  if ! galat=$(muat "Menghapus repo..." gh repo delete "$NAMA/$1" --yes 2>&1); then
    if [[ $galat == *delete_repo* ]]; then
      echo "Perlu izin hapus repo (cukup sekali)."
      gum confirm "Beri izin?" --affirmative "Ya" --negative "Tidak" || return 1
      alur_kode auth refresh -h github.com -s delete_repo || { jeda; return 1; }
      galat=$(muat "Menghapus repo..." gh repo delete "$NAMA/$1" --yes 2>&1) || { gagal "$galat"; jeda; return 1; }
    else
      gagal "$galat"; jeda; return 1
    fi
  fi
  ok "Repo $1 dihapus"; jeda
}

keluar_akun() {
  gum confirm "Logout?" --affirmative "Ya" --negative "Tidak" || return
  if muat "Logout..." gh auth logout -h github.com >/dev/null 2>&1; then
    NAMA=""; ok "Berhasil logout"
  else
    gagal "Logout gagal"
  fi
  jeda
}

butuh_nama() {
  [ -n "$NAMA" ] || ambil_nama
  [ -n "$NAMA" ] || { gagal "Cek internet"; jeda; return 1; }
}

bantuan() {
  kepala
  cat <<TEKS
Pilih menu: tombol panah, lalu Enter
Kembali   : tombol Esc
Awal      : tombol HOME

Login   : salin kode, tempel di browser
Repo    : Daftar repo, lalu pilih repo
Cepat   : ketik repoku nama-repo
Upload  : pilih file/folder dari HP
Edit    : Ctrl+O, Enter, Ctrl+X
Clone   : tersimpan di folder RepoKu
Update  : ambil versi baru dari GitHub

Versi $VERSI, by LP Tech
TEKS
  jeda
}

perbarui() {
  local file baru
  kepala
  file=$(mktemp) || return
  if ! muat "Memeriksa update..." curl -fsSL "$SUMBER_UPDATE" -o "$file"; then
    gagal "Gagal mengunduh (cek internet)"; rm -f "$file"; jeda; return
  fi
  baru=$(sed -n 's/^VERSI="\(v[0-9.]*\)".*/\1/p' "$file" | head -n1)
  if [ -z "$baru" ] || ! bash -n "$file" 2>/dev/null; then
    gagal "File update rusak"; rm -f "$file"; jeda; return
  fi
  if [ "$(printf '%s\n%s\n' "$VERSI" "$baru" | sort -V | tail -n1)" = "$VERSI" ]; then
    info "Sudah terbaru ($VERSI)"; rm -f "$file"; jeda; return
  fi
  gum confirm "Update $VERSI ke $baru?" --affirmative "Ya" --negative "Tidak" || { rm -f "$file"; return; }
  if bash "$file"; then
    rm -f "$file"; ok "Berhasil update ke $baru"; jeda
    exec "$PREFIX/bin/repoku"
  fi
  rm -f "$file"; gagal "Update gagal"; jeda
}

copot() {
  kepala
  info "Menghapus RepoKu dari Termux."
  echo "Repo hasil clone, login GitHub, dan paket tidak dihapus."
  gum confirm "Uninstall RepoKu?" --default=false --affirmative "Ya" --negative "Tidak" || return
  if rm -f "$PREFIX/bin/repoku" && rm -rf "$HOME/.cache/repoku"; then
    ok "RepoKu dihapus"; exit 0
  fi
  gagal "Gagal menghapus"; jeda
}

buka_langsung() {  # nama repo
  local repo
  kepala
  sudah_login || { gagal "Login dulu lewat menu Login GitHub"; jeda; return; }
  butuh_nama || return
  repo=$(muat "Membuka repo..." gh repo view "$NAMA/$1" --json name -q .name 2>/dev/null) ||
    { gagal "Repo $1 tidak ditemukan"; jeda; return; }
  menu_repo "$repo"
}

utama() {
  local c pilih
  for c in git gh gum curl; do
    command -v "$c" >/dev/null || { echo "Jalankan: pkg install $c"; exit 1; }
  done
  ambil_nama
  [ -z "$1" ] || buka_langsung "$1"
  while true; do
    kepala
    if sudah_login; then
      menu "" "Daftar repo" "Buat repo" "Logout" "Update" "Bantuan" "Uninstall" "Tutup"
    else
      menu "" "Login GitHub" "Update" "Bantuan" "Uninstall" "Tutup"
    fi
    pilih=$PILIH
    case "$pilih" in
      "Login GitHub") masuk ;;
      "Daftar repo")  butuh_nama && daftar_repo ;;
      "Buat repo")    buat_repo ;;
      "Logout")       keluar_akun ;;
      "Update")       perbarui ;;
      "Bantuan")      bantuan ;;
      "Uninstall")    copot ;;
      *) clear; exit 0 ;;
    esac
  done
}

if [ "$(basename "$0")" = "repoku" ]; then utama "$@"; else pasang; fi
