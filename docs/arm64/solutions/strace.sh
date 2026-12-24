#!/bin/bash
# Scripted solution for the strace lab, run on the-client by labrun.py.
# Follows the manual: use strace to find the UDP port the observer binds, then
# send that port to the live observer on the-server and confirm the reply.
cd "$HOME" || exit 2
echo "[*] host: $(hostname)  arch: $(uname -m)"
ping -c1 -W2 10.10.0.2 >/dev/null 2>&1 && echo "[*] the-server (10.10.0.2) reachable" || echo "[!] the-server not reachable"
file ./observer 2>/dev/null | sed 's/^/      /'
# The observer opens /var/run/config.txt (min max levels) before it reaches bind();
# strace reveals the ENOENT if it is missing, so supply a valid pair and re-run.
if [ ! -f /var/run/config.txt ]; then echo '1 44' | sudo tee /var/run/config.txt >/dev/null 2>&1; echo "[*] created /var/run/config.txt"; fi
# strace the local copy: it binds (revealing the port) then fails the host check and exits.
strace ./observer > /tmp/obs.out 2>&1
echo "[*] strace bind line:"; grep -m1 'bind(' /tmp/obs.out | sed 's/^/      /'
PORT=$(grep -oE 'sin_port=htons\(([0-9]+)\)' /tmp/obs.out | grep -oE '[0-9]+' | head -1)
if [ -z "$PORT" ]; then echo "[-] no bind port found via strace"; sed -n '1,25p' /tmp/obs.out; echo STRACE_FAILED; exit 1; fi
echo "[*] observer binds UDP port $PORT (from strace)"
OUT=$(python3 ./sendudp.py "$PORT" 2>&1)
echo "[*] sendudp.py $PORT -> $OUT"
echo "$OUT" | grep -q 'Yup, that is the port number!' && { echo STRACE_SOLVED; exit 0; }
echo STRACE_FAILED; exit 1
