#!/bin/bash
# The pubkey steps that are graded: visit sites in the lab's Firefox (needs Internet access).
# Typed into a login shell in the container, as in the lab's terminal.
C=pubkey.pubkey.student
( sleep 4; echo 'firefox https://www.usc.edu https://www.dav.org https://www.yahoo.com > /tmp/firefox-steps.log 2>&1 &'
  sleep ${FIREFOX_WAIT:-90}; echo exit ) | script -qfc "docker exec -it -e DISPLAY=$DISPLAY $C bash -l" /dev/null | tail -5
docker exec $C sh -c 'pgrep -f firefox >/dev/null && echo "firefox running"; tail -3 /tmp/firefox-steps.log; ls /home/ubuntu/.mozilla/firefox/'
