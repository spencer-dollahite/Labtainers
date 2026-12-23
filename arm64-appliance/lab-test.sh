#!/bin/bash
#
# Runs in the appliance as student with DISPLAY set (see boot-test.sh): start, exercise, stop and
# grade telnetlab with the installed framework, natively on arm64.  The student's keystrokes go
# through a pseudo terminal (script) into an interactive shell in the client container, so
# capinout records them as it does for a student.
#
set -uo pipefail
export LABTAINER_DIR=$HOME/labtainer/trunk PATH=$PATH:./bin
cd $HOME/labtainer/labtainer-student
mkdir -p $HOME/.local/share/labtainers; [ -f $HOME/.local/share/labtainers/email.txt ] || echo student@arm64.test > $HOME/.local/share/labtainers/email.txt
labtainer telnetlab -q 2>&1 | tail -5
docker ps --format '{{.Names}} {{.Image}} {{.Status}}'
docker exec telnetlab.server.student sh -c 'uname -m; systemctl is-system-running; pgrep -a xinetd'
( sleep 5; echo 'telnet 172.20.0.3'; sleep 8; echo ubuntu; sleep 4; echo wrongpw; sleep 8; echo ubuntu; sleep 4; echo ubuntu; sleep 8
  echo 'cat filetoview.txt'; sleep 4; echo exit; sleep 5
  echo 'ssh -o StrictHostKeyChecking=no ubuntu@172.20.0.3'; sleep 10; echo ubuntu; sleep 8; echo 'cat filetoview.txt'; sleep 4; echo exit; sleep 4; echo exit ) \
  | script -qfc 'docker exec -it telnetlab.client.student bash -l' /dev/null | tail -30
stoplab telnetlab 2>&1 | tail -2
cd $HOME/labtainer/labtainer-instructor
gradelab telnetlab 2>&1 | tee /tmp/telnetlab-grade.txt | tail -12
docker rm -f telnetlab-igrader >/dev/null 2>&1
grep -E '^student' /tmp/telnetlab-grade.txt | grep -q -E 'Y[^Y]+Y[^Y]+Y'
