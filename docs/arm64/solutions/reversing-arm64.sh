#!/bin/bash
# Scripted solution for the AArch64 reverse-engineering lab (reversing-arm64).
# Recovers the hidden access code (radare2 first, binutils fallback) and triggers
# the easter egg, confirming the lab is solvable from the student's seat.
cd "$HOME" || exit 2
echo "[*] arch: $(uname -m)  user: $(id -un)"
[ -x ./cadet ] || bash mkit.sh 2>/dev/null

CODE=$(r2 -q -c 'aaa; pv4 @ obj.secret' cadet 2>/dev/null | tr -d ' \r' | grep -m1 -E '^0x[0-9a-fA-F]+$')
if [ -z "$CODE" ]; then
    a=$(objdump -t cadet | awk '/ secret$/{print $1}' | tail -1)
    a=$(printf '%x' "0x$a")
    CODE=$(objdump -s -j .data cadet | awk -v A="$a" '$1==A{w=$2; printf "%d\n", strtonum("0x" substr(w,7,2) substr(w,5,2) substr(w,3,2) substr(w,1,2)); exit}')
fi
echo "      recovered access code: $CODE"

OUT=$(echo "$CODE" | ./cadet)
echo "$OUT" | sed 's/^/      /'
if echo "$OUT" | grep -q 'EASTER EGG'; then
    echo REVERSING_SOLVED
    exit 0
fi
echo REVERSING_FAILED
exit 1
