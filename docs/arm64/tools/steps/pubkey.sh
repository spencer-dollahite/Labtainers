#!/bin/bash
# The pubkey steps that are graded: visit sites in the lab's Firefox (needs Internet access).
C=pubkey.pubkey.student
for u in https://www.yahoo.com https://www.usc.edu https://www.dav.org; do
  docker exec -d -u ubuntu -w /home/ubuntu $C sh -c "firefox $u >/dev/null 2>&1"
  sleep 25
done
docker exec $C pgrep -f firefox >/dev/null && echo "firefox running"
