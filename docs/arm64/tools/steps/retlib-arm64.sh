#!/bin/bash
# retlib-arm64 graded steps (what a student does).  fixlocal compiled 'retlib'
# set-uid root and made exploit.py executable.  In the instrumented interactive
# login shell (so capinout records the output): run the exploit driver, which reads
# the program's disclosed libc address (defeating ASLR for this run with no host
# change), builds the return-to-libc chain setuid(0); system("/bin/sh"), and drives
# the resulting root shell to run 'id'.
C=retlib-arm64.retlib.student
docker exec -u ubuntu "$C" bash -lc 'cd ~ && chmod +x exploit.py 2>/dev/null; ls -l retlib exploit.py' 2>/dev/null
( sleep 4; printf 'cd ~\n'; sleep 1
  printf './exploit.py\n'; sleep 5
  printf 'exit\n'; sleep 2 ) | script -qfc "docker exec -it $C su - ubuntu" /dev/null | tail -50
echo "STEPS_DONE"
