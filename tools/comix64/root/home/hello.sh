# highway demo
name=world
echo "hello $name"
for f in a b c; do echo item $f; done
i=0
while [ $i -lt 3 ]; do i=$((i+1)); printf "%d " $i; done
echo
if [ -f /etc/motd ]; then echo motd ok; else echo no motd; fi
ls /etc | grep -i MOT
