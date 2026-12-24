#!/bin/bash
# printf-arm64 graded steps (what a student does).  Compile; run the program (its
# stdout is captured); then run the gdb command script in the instrumented login
# shell so capinout records the gdb session.  The lab shows the AArch64 calling
# convention: printf's arguments arrive in x0-x7 then on the stack.
C=printf-arm64.printf.student
docker exec -u ubuntu "$C" bash -lc 'cd ~ && bash mkit.sh 2>/dev/null; ls -l printTest gdbcmds' 2>/dev/null
( sleep 4; printf 'cd ~\n'; sleep 1
  printf 'echo hello > in.txt\n'; sleep 1
  printf './printTest < in.txt\n'; sleep 2
  printf 'gdb -q -batch -x gdbcmds ./printTest\n'; sleep 6
  printf 'exit\n'; sleep 2 ) | script -qfc "docker exec -it $C su - ubuntu" /dev/null | tail -60
echo STEPS_DONE
