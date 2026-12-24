#!/bin/bash
# fixlocal.sh -- per-container setup for the AArch64 return-to-libc lab.
#
# 1. /bin/sh -> zsh.  system("/bin/sh") invokes the shell; zsh keeps an elevated
#    euid where dash would drop it.  The chain also calls setuid(0) first, so the
#    real uid is 0 before the shell starts; the relink is kept for parity with the
#    x86 SEED lab and as a safeguard.
sudo rm -f /bin/sh
sudo ln -s /bin/zsh /bin/sh

cd $HOME
# Non-PIE so libc symbol OFFSETS are stable in the pinned image; the program is
# NOT position independent and its own code address is fixed, while libc is still
# subject to ASLR (handled per-process with setarch -R, see the manual).
gcc -g -o retlib -fno-stack-protector -z noexecstack -no-pie retlib.c -ldl
sudo chown root:root retlib
sudo chmod 4755 retlib
chmod +x exploit.py
