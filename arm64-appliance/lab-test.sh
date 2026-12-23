#!/bin/bash
#
# Runs in the appliance as student with DISPLAY set (see boot-test.sh).  Checks the cgroup v1
# hierarchy the Ubuntu 16.04 lab containers need, then starts labs with the installed framework,
# natively on arm64, and requires a running systemd in their containers:
#   telnetlab        start, the lab's telnet and ssh steps, stop, gradelab (three goals met)
#   wireshark-intro  start, systemd state, tshark step, stop
#   pubkey           start, systemd state, Firefox process started by the lab, stop
# The student's keystrokes go through a pseudo terminal (script) into an interactive shell in
# the client container, so capinout records them as it does for a student.
#
set -uo pipefail
export LABTAINER_DIR=$HOME/labtainer/trunk PATH=$PATH:./bin
fail=0
ok(){ echo "PASS  $*"; }; bad(){ echo "FAIL  $*"; fail=1; }
sysd(){ # container...: each must report a running (or degraded) systemd
  for c in "$@"; do
    s=$(docker exec "$c" systemctl is-system-running 2>/dev/null | head -1)
    for n in 1 2 3 4 5 6; do case "$s" in running|degraded) break;; esac; sleep 10; s=$(docker exec "$c" systemctl is-system-running 2>/dev/null | head -1); done
    case "$s" in running|degraded) ok "$c: systemd $s, $(docker exec "$c" uname -m)";; *) bad "$c: systemd '$s'";; esac
  done
}
fs=$(stat -fc %T /sys/fs/cgroup)
[ "$fs" = tmpfs ] && ok "cgroup v1 hierarchy (/sys/fs/cgroup is tmpfs)" || bad "/sys/fs/cgroup is $fs: the cgroup v1 hierarchy is not in effect"
grep -q 'systemd.unified_cgroup_hierarchy=0' /proc/cmdline && ok "kernel command line has systemd.unified_cgroup_hierarchy=0" || bad "kernel parameter missing"
docker info --format 'docker {{.ServerVersion}} {{.Architecture}} cgroup v{{.CgroupVersion}} driver {{.CgroupDriver}}'
cd $HOME/labtainer/labtainer-student
mkdir -p $HOME/.local/share/labtainers; [ -f $HOME/.local/share/labtainers/email.txt ] || echo student@arm64.test > $HOME/.local/share/labtainers/email.txt

echo "== telnetlab"
labtainer telnetlab -q 2>&1 | tail -3
sysd telnetlab.client.student telnetlab.server.student
docker exec telnetlab.server.student pgrep xinetd >/dev/null && ok "telnetlab server: xinetd started by systemd" || bad "telnetlab server: xinetd not running"
( sleep 5; echo 'telnet 172.20.0.3'; sleep 8; echo ubuntu; sleep 4; echo wrongpw; sleep 8; echo ubuntu; sleep 4; echo ubuntu; sleep 8
  echo 'cat filetoview.txt'; sleep 4; echo exit; sleep 5
  echo 'ssh -o StrictHostKeyChecking=no ubuntu@172.20.0.3'; sleep 10; echo ubuntu; sleep 8; echo 'cat filetoview.txt'; sleep 4; echo exit; sleep 4; echo exit ) \
  | script -qfc 'docker exec -it telnetlab.client.student bash -l' /dev/null | tail -30
stoplab telnetlab 2>&1 | tail -2
(cd $HOME/labtainer/labtainer-instructor && gradelab telnetlab 2>&1 | tee /tmp/telnetlab-grade.txt | tail -12; docker rm -f telnetlab-igrader >/dev/null 2>&1)
grep -E '^student' /tmp/telnetlab-grade.txt | grep -q -E 'Y[^Y]+Y[^Y]+Y' && ok "telnetlab graded: three goals met" || bad "telnetlab grading"

echo "== wireshark-intro"
labtainer wireshark-intro -q 2>&1 | tail -3
sysd wireshark-intro.wireshark-intro.student
docker exec -u ubuntu -w /home/ubuntu wireshark-intro.wireshark-intro.student sh -c "tshark -r telnet.pcap -Y 'frame contains \"john-password\"' -F pcap -w invalidpassword.pcap && test -s invalidpassword.pcap" && ok "wireshark-intro: tshark step" || bad "wireshark-intro: tshark step"
stoplab wireshark-intro 2>&1 | tail -2

echo "== pubkey"
labtainer pubkey -q 2>&1 | tail -3
sysd pubkey.pubkey.student
sleep 30
docker exec pubkey.pubkey.student pgrep -f firefox >/dev/null && ok "pubkey: Firefox running in the container" || bad "pubkey: Firefox not running"
stoplab pubkey 2>&1 | tail -2
[ $fail = 0 ] && echo "LAB TEST PASSED" || echo "LAB TEST FAILED"
exit $fail
