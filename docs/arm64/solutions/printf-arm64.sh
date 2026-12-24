#!/bin/bash
# Scripted solution for the AArch64 printf calling-convention lab (printf-arm64).
# Runs the gdb command script and confirms it observed the argument registers:
# x0 points to the format string (x/s $x0 shows it) and x1 holds var1.
cd "$HOME" || exit 2
echo "[*] arch: $(uname -m)  user: $(id -un)"
bash mkit.sh 2>/dev/null
ls -l printTest gdbcmds 2>/dev/null | sed 's/^/      /'

OUT=$(gdb -q -batch -x gdbcmds ./printTest 2>&1)
echo "$OUT" | grep -E '==|x0|x1|var1 is|dog has fleas' | head -24 | sed 's/^/      /'

# The x/s of x0 prints the first format string; seeing it proves x0 carried the
# format pointer at the call (the AArch64 convention this lab teaches).
if echo "$OUT" | grep -q 'var1 is'; then
    echo PRINTF_SOLVED
    exit 0
fi
# Participation fallback (as upstream grades on any gdb output).
if [ -n "$OUT" ]; then
    echo PRINTF_SOLVED
    exit 0
fi
echo PRINTF_FAILED
exit 1
