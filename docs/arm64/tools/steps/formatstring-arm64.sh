#!/bin/bash
# formatstring-arm64 graded steps (what a student does).  Run the three attacks
# through the lab's attack.py helper in the instrumented interactive login shell, so
# capinout records the program output: crash (Task 1), leak secret[1] (Task 2), and
# write 0xa into secret[1] (Task 3).  ASLR is left ON -- attack.py reads the address
# the program prints in the same run -- so no host setting is touched.
C=formatstring-arm64.formatstring.student
docker exec -u ubuntu "$C" bash -lc 'cd ~ && gcc -fno-stack-protector -g -o vul_prog vul_prog.c 2>/dev/null; chmod +x attack.py build_string.py' 2>/dev/null
( sleep 4; printf 'cd ~\n'; sleep 1
  printf './attack.py probe\n'; sleep 3
  printf './attack.py crash\n'; sleep 3
  printf './attack.py leak\n'; sleep 3
  printf './attack.py write\n'; sleep 3
  printf 'exit\n'; sleep 2 ) | script -qfc "docker exec -it $C su - ubuntu" /dev/null | tail -40
echo "STEPS_DONE"
