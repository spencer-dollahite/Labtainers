#!/bin/bash
#
# Compile the vulnerable program for the AArch64 buffer overflow lab.
#
# The program is NOT set-uid and needs no executable stack: the exploit
# redirects a saved return address into a function already in the binary
# (a return-to-function / code-reuse attack).  It is built non-PIE so the
# address of that function is fixed at link time, which keeps the attack
# deterministic and lets the task study ASLR separately.  There is no -m32
# on AArch64; the program is native 64-bit.
gcc -g -o stack -fno-stack-protector -no-pie stack.c
