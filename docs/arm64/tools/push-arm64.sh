#!/bin/bash
#
# push-arm64.sh <registry namespace> <local image> <repository name>
#
# Push one locally built arm64 image as <namespace>/<repository name>:latest, for the registry
# named by ARM64_REGISTRY.  Refuses unless the image is arm64 and the repository is new on
# Docker Hub or listed in ./created.txt (the names this script created earlier), so an existing
# repository is never overwritten.  Appends name, digest, size to ./pushed.txt.
# Log in first (docker login); the script does not handle credentials.
#
set -uo pipefail
ns=${1:?namespace}; src=${2:?local image}; name=${3:?repository name}; dst=$ns/$name
touch created.txt
if ! grep -qxF "$name" created.txt; then
  code=$(curl -s -o /dev/null -w '%{http_code}' "https://hub.docker.com/v2/repositories/$ns/$name/")
  [ "$code" = 404 ] || { echo "refusing: $dst exists or could not be checked (HTTP $code)"; exit 3; }
fi
arch=$(docker image inspect -f '{{.Architecture}}' "$src") || exit 4
[ "$arch" = arm64 ] || { echo "refusing: $src is $arch, not arm64"; exit 4; }
docker tag "$src" "$dst:latest"
out=$(docker push "$dst:latest" 2>&1); rc=$?
if echo "$out" | grep -q -i 'toomanyrequests'; then echo "rate limited, try later: $name"; exit 9; fi
[ $rc = 0 ] || { echo "push failed: $name: $(echo "$out" | tail -2)"; exit 5; }
grep -qxF "$name" created.txt || echo "$name" >> created.txt
digest=$(echo "$out" | grep -o 'sha256:[0-9a-f]*' | tail -1)
echo "$name $digest $(docker image inspect -f '{{.Size}}' "$dst:latest")" >> pushed.txt
echo "pushed $dst $digest"
