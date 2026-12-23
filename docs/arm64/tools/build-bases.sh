#!/bin/bash
#
# build-bases.sh <registry> [image ...]
#
# Build the Labtainers base images for the architecture of this Docker host and tag them
# <registry>/labtainer.<name>, in dependency order.  With no image names, builds all of the
# chains that build for arm64 (see ../README.md).  Run from anywhere; needs LABTAINER_DIR.
# Writes a log per image in $LOG_DIR (default: the current directory) and prints one line each.
#
set -uo pipefail
R=${1:?registry}; shift
W=$LABTAINER_DIR/scripts/designer/workspace; B=$LABTAINER_DIR/scripts/designer/base_dockerfiles
LOG_DIR=${LOG_DIR:-$(pwd)}
ALL="ubuntu-systemd base network network.ssh wireshark firefox tap netmon mysql java bird \
     ubuntu-systemd2 base2 network2 network.ssh2 wireshark2 grader \
     centos-systemd centos centos.xtra lamp lamp.xtra ldap ldap-client mariadb"
[ $# -gt 0 ] && ALL="$*"
mkdir -p $W/system/var/run/sshd
fail=0
for name in $ALL; do
  df=Dockerfile.labtainer.$name; args="--build-arg registry=$R"
  case $name in
    base)   args="--build-arg systemd_base=$R/labtainer.ubuntu-systemd" ;;
    base2)  args="--build-arg systemd_base=$R/labtainer.ubuntu-systemd2" ;;
    centos) args="--build-arg systemd_base=$R/labtainer.centos-systemd" ;;
    grader) df=Dockerfile.labtainer.grader2 ;;
    bird)   mkdir -p $W/zip; for f in bird-2.0.7.tar.gz bird-doc-2.0.7.tar.gz; do
              [ -s $W/zip/$f ] || wget -q -P $W/zip https://bird.network.cz/download/$f; done ;;
    ubuntu-systemd|ubuntu-systemd2|centos-systemd) args="" ;;
  esac
  cp $B/$df $W/
  (cd $W && docker build $args -f $df -t $R/labtainer.$name . ) > $LOG_DIR/build-$name.log 2>&1; rc=$?
  rm -f $W/$df
  if [ $rc = 0 ]; then echo "$name built $(docker image inspect -f '{{.Architecture}} {{.Size}}' $R/labtainer.$name)"; else echo "$name FAILED (see $LOG_DIR/build-$name.log)"; fail=1; fi
done
exit $fail
