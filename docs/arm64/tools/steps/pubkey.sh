#!/bin/bash
# The pubkey steps that are graded: visit sites in the lab's Firefox (needs Internet access).
C=pubkey.pubkey.student
for u in https://www.yahoo.com https://www.usc.edu https://www.dav.org; do
  docker exec -d -u ubuntu -w /home/ubuntu -e DISPLAY="$DISPLAY" $C sh -c "firefox $u >>/tmp/firefox-steps.log 2>&1"
  sleep 30
done
docker exec $C sh -c 'pgrep -f firefox >/dev/null && echo "firefox running"; tail -5 /tmp/firefox-steps.log; getent hosts www.usc.edu | head -1'
