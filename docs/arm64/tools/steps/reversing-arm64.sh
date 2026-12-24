#!/bin/bash
# reversing-arm64 graded steps.  Compile the target, reverse engineer it with
# radare2 to recover the hidden access code (an initialized global, not a string),
# and feed that code to the program so it prints its EASTER EGG line (captured by
# the instrumented shell).
C=reversing-arm64.cadet.student

docker exec -u ubuntu "$C" bash -lc 'cd ~ && bash mkit.sh 2>/dev/null; file cadet' 2>/dev/null

# Ship a small recovery helper into the container: radare2 first (the lab's tool),
# with a binutils fallback so the step is robust across radare2 versions.
docker exec -i -u ubuntu "$C" bash -c 'cat > /tmp/getcode.sh' <<'EOF'
cd "$HOME"
c=$(r2 -q -c 'aaa; pv4 @ obj.secret' cadet 2>/dev/null | tr -d ' \r' | grep -m1 -E '^0x[0-9a-fA-F]+$')
if [ -n "$c" ]; then printf '%s\n' "$c"; exit 0; fi
a=$(objdump -t cadet | awk '/ secret$/{print $1}' | tail -1)
[ -z "$a" ] && exit 1
a=$(printf '%x' "0x$a")
objdump -s -j .data cadet | awk -v A="$a" '$1==A{w=$2; printf "%d\n", strtonum("0x" substr(w,7,2) substr(w,5,2) substr(w,3,2) substr(w,1,2)); exit}'
EOF
CODE=$(docker exec -u ubuntu "$C" bash -lc 'bash /tmp/getcode.sh')

( sleep 4; printf 'cd ~\n'; sleep 1
  printf 'r2 -q -c "aaa; pdf @ main" ./cadet 2>/dev/null | grep -i secret\n'; sleep 6
  printf 'echo %s | ./cadet\n' "$CODE"; sleep 3
  printf 'exit\n'; sleep 2 ) | script -qfc "docker exec -it $C su - ubuntu" /dev/null | tail -60
echo STEPS_DONE
