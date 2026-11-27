
mydir="$(dirname $(realpath $0))"
echo "#!$(readlink /proc/$$/exe)" > "$mydir/00-$(basename $0)"
ls $mydir/splittext/*.txt > $mydir/text.log
#
if [ ! -s "$mydir/text.log" ]
then
echo "Tidak ada berkas teks"
exit 1
fi
#
cat $mydir/text.log|busybox awk -v mydir=$mydir '{
print "bash " mydir "/piperTTS.sh " $0"\nsleep 1\nmv "$0,mydir"/splittext/cache/\$(date +%s).txt\n#sleep 1"
}' >> "$mydir/00-$(basename $0)"
bash "$mydir/00-$(basename $0)"
mv $mydir/00-* $mydir/splittext/cache
