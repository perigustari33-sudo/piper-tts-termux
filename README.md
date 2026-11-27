
# 🎙️ Piper TTS Batch Converter (Termux)

Konversi teks panjang menjadi banyak file MP3 secara batch menggunakan **Piper TTS** dengan model suara Bahasa Indonesia (`id_ID-news_tts-medium-q8`), dijalankan sepenuhnya **offline** di **Termux** (Android).

Pipeline ini memecah teks per baris, lalu mengonversi setiap baris menjadi klip MP3 terpisah — cocok untuk membuat audio dari artikel, buku, subtitle, atau daftar kalimat.

---

## 📋 Daftar Isi

- [Fitur](#-fitur)
- [Prasyarat](#-prasyarat)
- [Instalasi](#-instalasi)
- [Struktur Berkas](#-struktur-berkas)
- [Cara Penggunaan](#-cara-penggunaan)
- [Alur Kerja Pipeline](#-alur-kerja-pipeline)
- [Detail Skrip](#-detail-skrip)
- [Output](#-output)
- [Catatan Teknis](#-catatan-teknis)
- [Lisensi](#-lisensi)

---

## ✨ Fitur

- 🔌 **100% Offline** — tidak butuh koneksi internet setelah setup awal.
- 🇮🇩 **Model Bahasa Indonesia** — `id_ID-news_tts-medium-q8` (Piper).
- 📄 **Batch Processing** — satu file teks → banyak MP3 (satu per baris).
- 🧹 **Auto-sanitasi teks** — menghapus `'`, `"`, `*`, mengganti `,` & `:` dengan `.`.
- 📦 **Auto-install dependency** — busybox, ffmpeg, espeak, sox, wget, pulseaudio, piper.
- 🗂️ **Auto-arsip** — file sumber dipindah ke `splittext/cache/` setelah diproses.
- 🎵 **Output MP3** — 128 kbps, 22050 Hz, mono.

---

## 🧰 Prasyarat

| Kebutuhan | Keterangan |
|-----------|------------|
| **Termux** | Wajib — skrip menolak berjalan di luar Termux |
| **Android** | 7.0+ (disarankan) |
| **Storage** | ± 200 MB (model + dependency) |
| **Internet** | Hanya saat instalasi awal (unduh dependency & model) |

> ⚠️ Skrip **hanya berjalan di Termux**. Menjalankan di Linux desktop akan ditolak oleh `pecahteksV1.1.sh`.

---

## 🚀 Instalasi

### 1. Install Termux

Unduh dari **F-Droid** (jangan dari Play Store — versi Play Store sudah usang):
👉 https://f-droid.org/packages/com.termux/

### 2. Update & upgrade paket

```bash
pkg update && pkg upgrade -y
```

### 3. Clone repo ini

```bash
git clone https://github.com/<username>/<repo>.git
cd <repo>
```

### 4. Siapkan model Piper

Letakkan file model `id_ID-news_tts-medium-q8.onnx` di direktori yang sama dengan skrip.

Unduh dari Hugging Face:

```bash
wget -O id_ID-news_tts-medium-q8.onnx \
  https://huggingface.co/rhasspy/piper-voices/resolve/main/id/id_ID/news/medium/id_ID-news_tts-medium.onnx

wget -O id_ID-news_tts-medium-q8.onnx.json \
  https://huggingface.co/rhasspy/piper-voices/resolve/main/id/id_ID/news/medium/id_ID-news_tts-medium.onnx.json
```

> 📌 Piper membutuhkan file konfigurasi `id_ID-news_tts-medium-q8.onnx.json` di samping model. Pastikan keduanya ada.

### 5. Beri izin eksekusi

```bash
chmod +x *.sh
```

Dependency lain (`busybox`, `ffmpeg`, `espeak`, `sox`, `wget`, `pulseaudio`, `piper`) akan **diinstal otomatis** oleh `piperMainTts.sh` saat pertama kali dijalankan.

---

## 📁 Struktur Berkas

```
.
├── piperMainTts.sh              # ⭐ Skrip utama (jalankan ini)
├── pecahteksV1.1.sh             # Pemecah teks per baris
├── mainPiperTts.sh              # Antrian pemrosesan
├── piperTTS.sh                  # Konverter teks → MP3
├── id_ID-news_tts-medium-q8.onnx       # Model suara (wajib)
├── id_ID-news_tts-medium-q8.onnx.json  # Konfigurasi model (wajib)
├── splittext/                   # Folder kerja (dibuat otomatis)
│   ├── 0001.txt
│   ├── 0002.txt
│   └── cache/                   # Arsip file yang sudah diproses
└── *.mp3                        # Hasil output
```

---

## 🎯 Cara Penggunaan

### Sintaks dasar

```bash
bash piperMainTts.sh <berkas.txt>
```

### Contoh

```bash
bash piperMainTts.sh artikel.txt
```

### Contoh teks (`artikel.txt`)

```
Halo, nama saya Budi.
Saya tinggal di Jakarta.
Hari ini cuaca sangat cerah!
```

### Hasil

```
artikel-1730000001.mp3
artikel-1730000002.mp3
artikel-1730000003.mp3
```

Setiap baris non-kosong → satu MP3.

### Aturan input

- ✅ Ekstensi yang diizinkan: `.txt`, `.log`, `.dat`
- ❌ **Tidak boleh** berekstensi `.sh`
- ❌ **Tidak boleh** ada spasi pada argumen
- ✅ File harus ada & tidak kosong
- ✅ Minimal mengandung satu huruf (`a-zA-Z`)

---

## 🔄 Alur Kerja Pipeline

```
┌─────────────────────────────┐
│     piperMainTts.sh         │  ← JALANKAN INI
│  (orkestrator utama)        │
└──────────────┬──────────────┘
               │
               ├─► 1. Cek & install binary
               │      (busybox, ffmpeg, espeak, sox, wget, pulseaudio)
               │
               ├─► 2. Install piper-tts-cli (.deb) jika belum ada
               │
               ├─► 3. Validasi argumen & skrip pendukung
               │
               ├─► 4. bash pecahteksV1.1.sh <input>
               │        └─ sanitasi teks
               │        └─ pecah per baris → splittext/NNNN.txt
               │
               └─► 5. bash mainPiperTts.sh
                        └─ untuk setiap splittext/*.txt:
                              └─ bash piperTTS.sh <file>
                                    ├─ piper → audio.wav
                                    ├─ ffmpeg → <nama>-<ts>.mp3
                                    └─ hapus audio.wav
                        └─ arsipkan sumber ke splittext/cache/
```

---

## 🧩 Detail Skrip

### `piperMainTts.sh` — Orkestrator Utama

- Memeriksa & menginstal semua binary yang dibutuhkan.
- Mengunduh & menginstal `piper-tts-cli-no-espeak-1.2.deb` jika `piper` belum tersedia.
- Memvalidasi keberadaan 3 skrip pendukung.
- Menjalankan `pecahteksV1.1.sh` → `mainPiperTts.sh`.

### `pecahteksV1.1.sh` — Pemecah Teks

- Wajib dijalankan di **Termux** (dicek via `readlink /proc/$$/exe`).
- Memastikan `busybox` terpasang (auto-install jika belum).
- Validasi ketat argumen input.
- Sanitasi teks:
  - Hapus `'`, `"`, `*`
  - Ganti `,` dan `:` → `.`
- Menulis tiap baris ke `splittext/0001.txt`, `0002.txt`, dst.

### `mainPiperTts.sh` — Antrian Pemrosesan

- Membuat daftar `splittext/*.txt` → `text.log`.
- Jika kosong → keluar ("Tidak ada berkas teks").
- Men-generate skrip `00-mainPiperTts.sh` via `awk` yang berisi perintah:
  - `bash piperTTS.sh <file>`
  - `sleep 1`
  - `mv <file> splittext/cache/$(date +%s).txt`
- Menjalankan skrip generator tersebut.

### `piperTTS.sh` — Konverter TTS

- Validasi argumen & keberadaan model.
- `piper -m id_ID-news_tts-medium-q8 -i <input> -f audio.wav`
- `ffmpeg -f f32le -ar 22050 -ac 1 -i audio.wav -c:a libmp3lame -b:a 128k <nama>-<ts>.mp3`
- Hapus `audio.wav` sementara.

---

## 📦 Output

| Item | Detail |
|------|--------|
| **Format** | MP3 |
| **Bitrate** | 128 kbps |
| **Sample rate** | 22050 Hz |
| **Channel** | Mono |
| **Nama file** | `<namafile>-<unix_timestamp>.mp3` |
| **Lokasi** | Direktori skrip |
| **Arsip sumber** | `splittext/cache/<timestamp>.txt` |

---


## 🤝 Kontribusi

Pull request & issue sangat diterima. Untuk perubahan besar, buka issue terlebih dahulu untuk mendiskusikan apa yang ingin diubah.

---

## 📄 Lisensi

MIT License — bebas digunakan, dimodifikasi, dan didistribusikan dengan tetap menyertakan atribusi.

---

## 🙏 Kredit

- [Piper TTS](https://github.com/rhasspy/piper) — Rhasspy
- [Piper Voices](https://huggingface.co/rhasspy/piper-voices) — model suara
- [Termux](https://termux.dev/) — terminal Android
- Model `id_ID-news_tts-medium-q8` — kontributor Piper Voices
