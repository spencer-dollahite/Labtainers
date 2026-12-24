#!/bin/bash
# fixlocal.sh -- per-container setup for the AArch64 reverse-engineering lab.
# Parameterization has just replaced MAGICCODE in cadet.c with this student's
# random access code; compile the target so the code is baked into the binary.
cd $HOME
bash mkit.sh
chmod +x cadet mkit.sh
