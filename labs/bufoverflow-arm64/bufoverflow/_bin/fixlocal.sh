#!/usr/bin/env bash
# fixlocal.sh -- per-container fixes for the AArch64 buffer overflow lab.
#
# Keep /bin/sh as dash (the default).  The shellcode runs execve("/bin/sh", NULL,
# NULL); dash runs the piped commands reliably with a null argv/envp.  (The x86
# SEED lab relinks /bin/sh to zsh only to keep set-uid privilege across the exec;
# this lab is not set-uid, and zsh is unreliable with a null environment.)
cd $HOME
./compile.sh
