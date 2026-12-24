#!/bin/bash
# Build the target: no optimization (-O0) and a fixed load address (-no-pie) so
# the disassembly is stable and straightforward to reverse statically.
cd $HOME
gcc -g -O0 -no-pie -o cadet cadet.c
