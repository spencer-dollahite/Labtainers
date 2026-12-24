#!/usr/bin/env bash
# precheck.sh -- record local settings for grading context.
# Reports the host-wide ASLR setting.  This lab does NOT require it to be changed:
# the exploit disables randomization for its own processes with setarch -R.
sudo sysctl -a 2>/dev/null | grep kernel.randomize_va_space
