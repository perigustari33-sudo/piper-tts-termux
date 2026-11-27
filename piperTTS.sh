
if [ -z "$1" ]
then
echo "Tidak ada parameter"
echo "Gunakan: bash $0 text.txt"
exit 1
fi

if [ ! -f "$1" ]
then
echo "Tidak ada berkas $1 atau salah ejaan"
echo "Gunakan: bash $0 text.txt"
exit 1
fi


mydir="$(cd $(dirname $0) && pwd -P)"
berkas="$(basename $1)"
output=${berkas%.txt}
echo ""
echo ">>> ke $mydir"
cd $mydir
if [ ! -f "$mydir/id_ID-news_tts-medium-q8.onnx" ]
then
echo ""
echo ">>> Model suara tidak tersedia di $mydir"
echo ""
exit 1
fi
echo ""
echo -n ">>> Data Voice tersedia: "
ls|grep "\.onnx$"
#piper -m id_ID-news_tts-medium -i $mydir/text.txt -f $mydir/audio.wav
echo ">>> input: $1"
$(which piper) -m id_ID-news_tts-medium-q8 -i $1 -f $mydir/audio.wav \

ffmpeg -f f32le -ar 22050 -ac 1 -i "$mydir/audio.wav" -c:a libmp3lame -b:a 128k "$mydir/$output-$(date +%s).mp3"
echo "$0 selesai"
rm $mydir/audio.wav
sleep 2
echo ""
