#!/bin/bash

# Mendapatkan direktori skrip dan path binari
mydir="$(cd "$(dirname "$0")" && pwd -P)"
pathbin=$PREFIX/bin

# Fungsi untuk memeriksa keberadaan binari
check_binary() {
    local binary=$1
    if ! command -v "$binary" &> /dev/null; then
        echo "Error: $binary tidak ditemukan!"
        echo "Mencoba instalasi..."
        pkg install "$binary" -y
        sleep 3
        
        if [ ! -f "$pathbin/$binary" ]; then
            echo -e "\n>>> Gagal menginstal $binary"
            echo -e ">>> Pastikan untuk melakukan pkg update terlebih dahulu"
            exit 1
        fi
    fi
}

# Memeriksa semua binari yang diperlukan
required_binaries=("busybox" "ffmpeg" "espeak" "sox" "wget" "pulseaudio")
for binary in "${required_binaries[@]}"; do
    check_binary "$binary"
done
#
if [ ! -f "$pathbin/piper" ]
then
wget -O $mydir/piper-tts-cli-no-espeak-1.2.deb https://yadisupri.cloud-ip.cc/android/piper-tts-cli-no-espeak-1.2.deb
sleep 1
apt install -f $mydir/piper-tts-cli-no-espeak-1.2.deb
fi
# Memeriksa parameter input
if [ -z "$1" ]; then
    echo -e "\n>>> Penggunaan salah"
    echo -e ">>> Gunakan: bash $0 mytext"
    exit 1
fi

# Memeriksa keberadaan skrip pendukung
required_scripts=("pecahteksV1.1.sh" "mainPiperTts.sh" "piperTTS.sh")
for script in "${required_scripts[@]}"; do
    if [ ! -f "$mydir/$script" ]; then
        echo -e "\n>>> Skrip $script tidak ditemukan"
        exit 1
    fi
done

# Menjalankan skrip pendukung
echo -e "\n>>> Masuk ke direktori: $mydir"
bash "$mydir/pecahteksV1.1.sh" "$1"
sleep 1
bash "$mydir/mainPiperTts.sh"

echo -e "\n>>> $(basename $0) selesai"
