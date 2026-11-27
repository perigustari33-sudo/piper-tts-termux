#!/bin/bash
mydir="$(cd $(dirname "$0") && pwd -P)"
if [ -z "$(echo $(readlink /proc/$$/exe)|grep termux)" ]
then
echo -e "\n>>> maaf: $0 harus dijalankan di termux"
exit 1
fi
#
if [ ! -f "$(dirname $(readlink /proc/$$/exe)/busybox)" ]
then
echo -e "\n>>> Busybox tidak terpasang\n>>> Akan dipasang dulu busybox.."
pkg install busybox -y
busybox --install -s "$(dirname $(readlink /proc/$$/exe))"
fi
#
echo "Current dir: $mydir"
if [ -n "$(echo $1|grep "\.sh$")" ]
then
echo -e ">>> tidak boleh berekstensi sh,\n>>> Extensi yang diharapkan: txt, log, dat.\n"
exit 1
fi
if [ -z "$1" ]
then
echo -e ">>> Gunakan: bash $0 /berkas.txt\n"
exit 1
fi
##
if [ -n "$2" ]
then
echo -e ">>> Salah: jangan ada spasi\n>>> Gunakan: bash $0 /berkas.txt\n"
exit 1
fi
##
 if [ ! -f "$1" ]
then
echo -e "\n>>> tidak ada berkas $1 atau salah ejaan\n"
exit 1
fi
##
 if [ ! -s "$1" ]
then
echo -e "\n>>> Ada $1 tapi kosong"
exit 1
fi 

cat $(realpath $1)|grep "[a-zA-Z]" > $mydir/mytext.log
text=$mydir/mytext.log
if grep -q "'" $text; then
    tr -d "'" < $text > $mydir/file.tmp && mv $mydir/file.tmp $text
fi
sleep 1
if grep -q "\"" $text; then
    tr -d '\"' < $text > $mydir/file.tmp && mv $mydir/file.tmp $text
fi

if grep -q "*" $text; then
    tr -d '*' < $text > $mydir/file.tmp && mv $mydir/file.tmp $text
fi

if grep -q "," $text; then
    busybox sed -i "s/,/./g" $text
fi

if grep -q ":" $text; then
    busybox sed -i "s/:/./g" $text
fi

 if [ ! -d "$mydir/splittext" ]
then
mkdir -p $mydir/splittext/cache
fi

echo "#!$(readlink /proc/$$/exe)" > "$mydir/00-$(basename $0)"
cat $text|awk -v splitdir=$mydir/splittext '{
print "text" NR "=\"" $0 "\""
print "echo \"$text" NR "\" > " splitdir "/$(printf \x27%04d\x27 " NR ").txt"
}' >> "$mydir/00-$(basename $0)"

bash "$mydir/00-$(basename $0)"
echo
echo ">>> Menduplikat text per baris selesai"
echo
