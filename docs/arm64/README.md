# Labtainers on arm64

Labtainers images are published for amd64.  This directory documents what the framework needs to
run labs natively on arm64 Linux hosts (e.g., an Ubuntu arm64 VM on Apple Silicon), what was changed,
and what remains.  Behaviour on x86_64 is unchanged.  Per-lab status is in `LAB-STATUS.md`.

## What the framework does on arm64

* **Architecture.** `scripts/labtainer-student/bin/HostArch.py` names the architecture of the images
  Docker will run: that of the host, unless the standard Docker variable `DOCKER_DEFAULT_PLATFORM`
  names another (e.g., `linux/arm64` for an emulated run on an x86_64 host).
* **Registry.** `config/labtainer.config` accepts `ARM64_REGISTRY`.  When it is set and the
  architecture is arm64, it replaces `DEFAULT_REGISTRY`; otherwise it is ignored.  Image names and
  tags are unchanged: `<ARM64_REGISTRY>/<lab>.<container>.student` and `<ARM64_REGISTRY>/labtainer.<base>`.
  Pulls on x86_64 are untouched.  The setting ships commented out; nothing has been published.
  (The alternative, multi-architecture manifest lists under the existing `labtainers/` names, needs
  no registry setting but requires `InspectRemoteReg.py` to select a manifest by architecture, and
  can only be published by the owner of that namespace.)
* **Clear failure.** At lab start, an image whose architecture differs from the host's stops the
  start with a message naming the lab, the image and both architectures (`checkImageArch` in
  `labutils.py`).  Without it the containers start and each fails with an exec format error.
* **capinout.** `tool-src/capinout/mkit.sh` names the amd64 executable `capinout` as before and
  the executable for another architecture `capinout.<machine>` (`capinout.aarch64`).  On an x86_64
  system with `g++-aarch64-linux-gnu` it builds both, so one distribution serves both architectures.
  `CopyLabBin` installs the matching one as `/usr/sbin/capinout` in each container.
* **Host install.** `setup_scripts/install-docker-ubuntu.sh` and `install-docker-debian.sh` name
  the Docker apt repository architecture with `dpkg --print-architecture` instead of `amd64`.

## Base images

The Ubuntu base images descend from two third-party images that are published for amd64 only:
`solita/ubuntu-systemd` (Ubuntu 16.04: `labtainer.base`) and `jrei/systemd-ubuntu:20.04`
(`labtainer.base2`).  `Dockerfile.labtainer.ubuntu-systemd` and `Dockerfile.labtainer.ubuntu-systemd2`
reproduce them from the multi-architecture `ubuntu:16.04` and `ubuntu:20.04` images.  The base
Dockerfiles take the parent as a build argument whose default is the image used until now:

    cd scripts/designer/workspace
    mkdir -p system/var/run/sshd        # an empty directory the network image adds; git does not keep it
    R=<arm64 registry>
    docker build -f ../base_dockerfiles/Dockerfile.labtainer.ubuntu-systemd -t $R/labtainer.ubuntu-systemd .
    docker build -f ../base_dockerfiles/Dockerfile.labtainer.base --build-arg systemd_base=$R/labtainer.ubuntu-systemd -t $R/labtainer.base .
    docker build -f ../base_dockerfiles/Dockerfile.labtainer.network --build-arg registry=$R -t $R/labtainer.network .
    docker build -f ../base_dockerfiles/Dockerfile.labtainer.ubuntu-systemd2 -t $R/labtainer.ubuntu-systemd2 .
    docker build -f ../base_dockerfiles/Dockerfile.labtainer.base2 --build-arg systemd_base=$R/labtainer.ubuntu-systemd2 -t $R/labtainer.base2 .

and so on down each chain (`--build-arg registry=$R`).  Other changes to the base Dockerfiles:

* `gcc-multilib` (32-bit x86 builds) is installed only when the image architecture is amd64; it
  does not exist elsewhere.
* `labtainer.base` uses the distribution apt sources (ports.ubuntu.com) instead of the NPS mirror
  when the architecture is not amd64; the mirror carries amd64 only.
* `labtainer.base` pins `pip<21`.  The unpinned upgrade now fetches a pip that needs Python 3 and
  fails on Ubuntu 16.04 on any architecture.
* `labtainer.tap` and `labtainer.java` took their parent from the fixed `mfthomps/` namespace;
  they now take a `registry` argument that defaults to `mfthomps`.
* `system/sbin/setup` is the host set-up script of `solita/ubuntu-systemd`, which the framework
  runs for Ubuntu 16.04 images (`docker run ... setup`).

Lab images are built with the unchanged `rebuild.py -b -L <lab>` on an arm64 host (or with
`DOCKER_DEFAULT_PLATFORM=linux/arm64` under qemu-user emulation).

Not ported: the CentOS chain (`centos/systemd` is amd64 only; the base carries an x86-64
`/sbin/login` and an x86_64 RPM), `labtainer.kali`, `labtainer.metasploitable`, `labtainer.wine`,
`labtainer.ghidra`, and the Ubuntu 24.04 chain (`base3`, `network3`, `firefox3`), which no lab in
`labs/` uses.

## Host requirement

Ubuntu 16.04 containers need the cgroup v1 systemd hierarchy, on arm64 as on x86_64.
`install-docker-ubuntu.sh` sets `systemd.unified_cgroup_hierarchy=0` on the kernel command line;
on a host without it those containers freeze at start ("Failed to mount cgroup at
/sys/fs/cgroup/systemd").

## Testing

See the testing section at the end of `LAB-STATUS.md`.
