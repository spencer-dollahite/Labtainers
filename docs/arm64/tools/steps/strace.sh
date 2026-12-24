#!/bin/bash
# strace graded steps (what a student does).  On the-client, strace the local
# observer to reveal the UDP port it binds, then send that port to the live
# observer on the-server and confirm the reply.  Driven through the instrumented
# interactive login shell so capinout records sendudp.py.stdout and the strace
# command lands in ~/.bash_history (the strace_count goal).  No host change.
C=strace.the-client.student
S=strace.the-server.student

# The observer opens /var/run/config.txt before bind(); supply a valid pair, and
# make sendudp.py runnable as ./sendudp.py so capinout records sendudp.py.stdout.
docker exec "$C" sh -c '[ -f /var/run/config.txt ] || echo "1 44" > /var/run/config.txt' 2>/dev/null
docker exec -u ubuntu "$C" sh -c 'cd ~ && { head -1 sendudp.py | grep -q "^#!" || sed -i "1i #!/usr/bin/env python3" sendudp.py; }; chmod +x sendudp.py' 2>/dev/null

# Start the server observer if systemd did not (parity with the telnetlab steps).
if [ "$NO_SYSTEMD" = 1 ] 2>/dev/null; then
  docker exec "$S" sh -c 'pgrep -f "/observer" >/dev/null 2>&1 || (cd /home/ubuntu && nohup ./observer >/tmp/obs.srv 2>&1 &)' 2>/dev/null
  echo "HAND-STARTED: server observer"
fi

( sleep 4; printf 'cd ~\n'; sleep 1
  printf 'strace ./observer > obs.out 2>&1\n'; sleep 5
  printf 'PORT=$(grep -oE "htons[(]([0-9]+)[)]" obs.out | grep -oE "[0-9]+" | head -1); echo PORT=$PORT\n'; sleep 2
  printf './sendudp.py $PORT\n'; sleep 4
  printf 'exit\n'; sleep 2 ) | script -qfc "docker exec -it $C su - ubuntu" /dev/null | tail -30
echo "STEPS_DONE"
