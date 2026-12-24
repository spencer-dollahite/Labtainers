#!/bin/bash
# printf-arm64 graded steps (what a student does).  Compile, then run the gdb
# command script in the instrumented interactive login shell so capinout records
# gdb.stdout (the lab is graded on the student's gdb exploration, as upstream printf).
C=printf-arm64.printf.student
docker exec -u ubuntu "$C" bash -lc 'cd ~ && bash mkit.sh 2>/dev/null; ls -l printTest gdbcmds' 2>/dev/null
( sleep 4; printf 'cd ~\n'; sleep 1
  printf 'gdb -q -batch -x gdbcmds ./printTest\n'; sleep 6
  printf 'exit\n'; sleep 2 ) | script -qfc "docker exec -it $C su - ubuntu" /dev/null | tail -60
echo STEPS_DONE
