# Lab status on arm64

Status of each lab in `labs/` for native arm64 hosts (e.g., Apple Silicon running an arm64 Linux VM).
The same data is in `lab-status.csv` and `lab-status.json`.  See `README.md` in this directory
for how the framework selects arm64 images and how the base images are built.

Status values:

* **as-is**: the lab's own files need no change.  It runs once arm64 builds of its base images and of
  the lab images exist; the base images build for arm64 from this branch.
* **small-change**: a change is still needed in the lab or in a base image, or the lab could not
  be verified.  The reason column says what.
* **cannot**: the lab depends on x86 execution (32-bit or x86-64 exploit semantics, x86-only
  third-party programs, Wine, an i386 root filesystem).  These labs are x86_64 only.  They are listed
  with a one-line reason in `config/x86-only-labs.txt`, and on an arm64 host the lab start stops
  before any pull with that reason.

Totals: 89 labs: 48 as-is, 23 small-change, 18 cannot (x86_64 only).  Built and started on arm64 from this branch: 26.  Built (or published images) and started on x86_64 with this branch: 14.

## How to read the two run columns

"arm64 run" and "x86_64 run" record what was actually done with this branch, as opposed to the
status, which for a lab that was not run is a classification from its Dockerfiles and files.

* **Every arm64 run recorded here is emulated: qemu-user on an x86_64 host**
  (`DOCKER_DEFAULT_PLATFORM=linux/arm64`).  None is from a native arm64 machine.
* The runs were made by `tools/labrun.py` and `tools/gradeall.py`: build with `rebuild.py -b -L`,
  start with `labtainer <lab> -q -r`, check in every container the architecture, the systemd state,
  the `capinout` program and a login shell of the lab user, stop with `stoplab`, then run `gradelab` on
  the archive.  No lab step is performed, so no goal is expected to be met; "gradelab ran" means it
  produced the grade table and "gradelab error" that it reported an error for the untouched lab (where
  both columns are filled the result is the same on both architectures).
* Four labs were instead driven by hand through their own steps and graded; their cells say so.
* The test host boots with cgroup v2 only.  Ubuntu 16.04 and CentOS 7 containers do not get a running
  systemd there on either architecture ("systemd not running"); they need the cgroup v1 hierarchy
  that `install-docker-ubuntu.sh` configures.  Services of those labs were therefore not running
  during these runs, and a lab start that waits for a service ran into the time limit.
* On x86_64 the lab images were built from this branch on the published amd64 base images.

| Lab | Status | Base images | Reason / note | arm64 run (emulated) | x86_64 run |
| --- | --- | --- | --- | --- | --- |
| acl | as-is | centos.xtra | CentOS 7 base chain builds for arm64 from this branch | built; started 1/1; systemd not running; shell in each container; stopped; gradelab error | not run |
| arp-spoof | as-is | network2 wireshark2 |  | built; started 4/4; systemd running; shell in each container; stopped; gradelab ran | build failed |
| backups | small-change | centos.xtra | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| backups2 | small-change | centos.xtra network | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| bird-bgp | as-is | bird netmon network tap | labtainer.bird builds for arm64 (BIRD 2.0.7 from source; the tarball is fetched as create_bird_image.sh does) | built; started 11/11; systemd partial; shell in each container; stopped; gradelab ran | not run |
| bird-ospf | small-change | bird netmon network tap | labtainer.bird builds for arm64 (BIRD 2.0.7 from source; the tarball is fetched as create_bird_image.sh does) | not run | not run |
| buf64 | cannot | base | x86-64 exploit lab: ships x86-64 shellcode (shell.asm) and the manual, exploit and grading assume the x86-64 stack layout | stops at start with the x86_64-only message | not run |
| bufoverflow | cannot | base | 32-bit x86 exploit lab: programs are built with gcc -m32 and the shellcode, stack layout and addresses are i386; arm64 has no 32-bit x86 execution | stops at start with the x86_64-only message | not run |
| capabilities | as-is | network |  | built; started 1/1; systemd not running; shell in each container; stopped; gradelab error | built; started 1/1; systemd not running; shell in each container; stopped; gradelab error |
| centos-log | as-is | centos.xtra | CentOS 7 base chain builds for arm64 from this branch | built; started 1/1; systemd not running; shell in each container; stopped; gradelab error | not run |
| centos-log2 | small-change | centos.xtra | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| cgc | cannot | ghidra wireshark | DARPA CGC services and libraries are 32-bit i386 binaries (libcgc.so, libpov.so, i686 compat libraries); base is labtainer.ghidra | stops at start with the x86_64-only message | not run |
| cyberciege | cannot | wine | runs a Windows x86 program (CyberCIEGE) under Wine with i386 packages; no arm64 Wine in the base distribution | stops at start with the x86_64-only message | not run |
| db-access | as-is | base mysql network | labtainer.mysql installs mysql-server from the Ubuntu 16.04 archive, which has arm64 packages | built; started 5/5; systemd not running; shell in each container; stopped; gradelab error | built; started 5/5; systemd not running; shell in each container; stopped; gradelab error |
| denyhost | as-is | network |  | built; started 2/2; systemd not running; shell in each container; stopped; gradelab ran | built; started 2/2; systemd not running; shell in each container; stopped; gradelab ran |
| dhcp-test | as-is | network |  | built; started 2/2; systemd not running; shell in each container; stopped; gradelab ran | built; started 2/2; systemd not running; shell in each container; stopped; gradelab ran |
| dmz-example | small-change | lamp network | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| dmz-lab | small-change | lamp.xtra network | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| dns | as-is | netmon network network2 tap |  | built; started 8/8; systemd partial; shell in each container; stopped; gradelab ran | built; started 8/8; systemd partial; shell in each container; stopped; gradelab ran |
| file-deletion | as-is | base |  | built; started 1/1; systemd not running; shell in each container; stopped; gradelab ran | built; started 1/1; systemd not running; shell in each container; stopped; gradelab ran |
| file-integrity | small-change | centos.xtra | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| format64 | cannot | base | x86-64 exploit lab: the manual and grading assume the x86-64 calling convention and address layout | stops at start with the x86_64-only message | not run |
| formatstring | cannot | base | 32-bit x86 exploit lab (gcc -m32; i386 stack layout and addresses) | stops at start with the x86_64-only message | not run |
| gdb-cpp | as-is | base2 | debugs C++ source with gdb; any register or address shown in the manual differs on arm64 | built; started 1/1; systemd running; shell in each container; stopped; gradelab ran | built; started 1/1; systemd running; shell in each container; stopped; gradelab ran |
| gdblesson | as-is | base | debugs C source with gdb; any register or address shown in the manual differs on arm64 | built; started 1/1; systemd not running; shell in each container; stopped; gradelab ran | built; started 1/1; systemd not running; shell in each container; stopped; gradelab ran |
| ghidra | cannot | base ghidra2 | the service under analysis (cadet01) is a 32-bit i386 executable that the server container runs, with i686 compat libraries; labtainer.ghidra2 has no Dockerfile in the repository and derives from the CentOS chain | stops at start with the x86_64-only message | not run |
| grassmarlin | cannot | wireshark | GrassMarlin 3.2.1 is distributed only as an amd64 .deb with bundled x86-64 native libraries | stops at start with the x86_64-only message | not run |
| grfics | cannot | base network wine | the hmi container runs a Windows x86 program under Wine (labtainer.wine, i386 packages) | stops at start with the x86_64-only message | not run |
| httplab | as-is | network |  | built; started 2/2; systemd not running; shell in each container; stopped; gradelab ran | built; started 2/2; systemd not running; shell in each container; stopped; gradelab ran |
| ida | cannot | base | IDA Free 7.0 is an x86-64 Linux installer (idafree70_linux.run) and the sample is built with gcc -m32 | stops at start with the x86_64-only message | not run |
| ida2 | cannot | base | IDA Free 7.0 is an x86-64 Linux installer (idafree70_linux.run) and the sample is built with gcc -m32 | stops at start with the x86_64-only message | not run |
| iptables | as-is | network | deprecated: the framework starts iptables2 in its place | built; start redirects to iptables2 | built; start redirects to iptables2 |
| iptables-ics | small-change | firefox wireshark | plc builds OpenPLC_v3 from source (git clone) at image build; build on arm64 not verified | client images built; the OpenPLC build uses sudo, which does not work under qemu-user emulation: not verified | not run |
| iptables2 | as-is | network.ssh2 network2 wireshark2 |  | built; started 3/3; systemd running; shell in each container; stopped; gradelab error | build failed |
| kali-test | cannot | kali metasploitable | victim is labtainer.metasploitable (an i386 Ubuntu 8.04 root filesystem); labtainer.kali derives from kalilinux/kali-linux-docker, which is no longer published; ships an x86-64 geckodriver | stops at start with the x86_64-only message | not run |
| ldap | as-is | firefox network2 wireshark2 |  | built; started 4/4; systemd partial; shell in each container; stopped; gradelab ran | built; started 4/4; systemd partial; shell in each container; stopped; gradelab ran |
| ldaptst | as-is | ldap ldap-client | CentOS 7 base chain builds for arm64 from this branch | built; started 2/2; systemd not running; shell in each container; stopped; gradelab ran | not run |
| liveforensics | cannot | fedora:24 | FROM fedora:24, published for amd64 only, plus the CERT forensics x86_64 RPM repository and an x86 memory image workflow | stops at start with the x86_64-only message | not run |
| local-dns | as-is | network wireshark |  | built; started 4/4; systemd not running; shell in each container; stopped; gradelab ran | not run |
| macs-hash | as-is | base |  | built; started 1/1; systemd not running; shell in each container; stopped | built; started 1/1; systemd not running; shell in each container; stopped; gradelab ran |
| mariadbtst | small-change | ldap mariadb mariadb-client | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| metasploit | cannot | kali metasploitable | victim is labtainer.metasploitable (an i386 Ubuntu 8.04 root filesystem of deliberately vulnerable i386 services); labtainer.kali derives from kalilinux/kali-linux-docker, which is no longer published | stops at start with the x86_64-only message | not run |
| netflow | small-change | wireshark | does not build from source on any architecture: the large file named in config/bigexternal.txt is no longer downloadable; SiLK build on arm64 not verified | build failed (external file download) | not run |
| network-basics | as-is | network.ssh2 network2 |  | built; started; ping and arp; stopped; graded (arp Y) | not run |
| nix-commands | as-is | base |  | not run | not run |
| nmap-discovery | as-is | network |  | not run | not run |
| nmap-ssh | as-is | network |  | not run | not run |
| onewayhash | as-is | base |  | not run | not run |
| ossec | small-change | lamp.xtra network.ssh2 | web_server needs the CentOS/LAMP chain; the Atomicorp repository used for ossec-hids must be checked for arm64 packages | not run | not run |
| overrun | as-is | base2 | data-structure overrun in C; offsets shown in the manual may differ on arm64 | not run | not run |
| packet-introspection | as-is | wireshark |  | not run | not run |
| parallel | as-is | base2 |  | not run | not run |
| pass-crack | as-is | base |  | not run | not run |
| pcap-lib | small-change | wireshark | does not build from source on any architecture: the large file named in config/bigexternal.txt is no longer downloadable | build failed (external file download) | not run |
| pcapanalysis | as-is | wireshark |  | not run | not run |
| plc | small-change | base network | sys_management ships a prebuilt x86-64 plc executable (plc.c and build.sh are present): rebuild it for arm64 in the Dockerfile or at fixlocal | built; started 3/3; systemd not running; shell in each container; stopped; gradelab ran | not run |
| plc-app | small-change | base network | sys_management ships a prebuilt x86-64 plc executable (plc.c and build.sh are present): rebuild it for arm64 in the Dockerfile or at fixlocal | not run | not run |
| plc-forensics | as-is | network wireshark |  | not run | not run |
| plc-forensics-adv | as-is | network wireshark |  | not run | not run |
| plc-traffic | cannot | base firefox netmon tap wireshark | the netmon container installs the amd64-only GrassMarlin .deb; the hmi container also carries prebuilt x86-64 OpenPLC objects | stops at start with the x86_64-only message | not run |
| printf | cannot | base2 | studies i386 stack contents of printf (gcc -m32) | stops at start with the x86_64-only message | not run |
| pubkey | as-is | firefox | first test case (Firefox) | built; started; Firefox visited three sites; stopped; graded (visited 10, 3 sites Y) | not run |
| quantum | as-is | java | labtainer.java builds for arm64 from this branch | built; started 1/1; systemd not running; shell in each container; stopped; gradelab ran | not run |
| radius | small-change | base centos.xtra network | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| remote-dns | as-is | network wireshark |  | not run | not run |
| retlibc | cannot | base | 32-bit x86 return-to-libc exploit lab (gcc -m32; i386 calling convention) | stops at start with the x86_64-only message | not run |
| routing-basics | small-change | lamp network2 | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| routing-basics2 | small-change | lamp network | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| setuid-env | as-is | base | no architecture-specific content found | not run | not run |
| snort | small-change | firefox lamp.xtra network wireshark | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| softplc | small-change | base | deprecated: the framework starts plc-traffic in its place, which is x86_64 only | built; start redirects to plc-traffic and stops with the x86_64-only message | not run |
| softplc2 | small-change | base firefox wireshark | hmi ships prebuilt x86-64 OpenPLC build products (hello/build/*.o, .so) that must be removed or rebuilt; pip installs PySide2, which has no Python 2 arm64 wheel (slave-device); OpenPLC builds from source | not run | not run |
| sql-inject | as-is | firefox lamp.xtra | CentOS 7 base chain builds for arm64 from this branch | built; started 2/2; systemd not running; shell in each container; stopped; gradelab error | not run |
| ssh-agent | as-is | network |  | not run | not run |
| ssh-tunnel | as-is | base2 network.ssh2 |  | not run | not run |
| sshlab | as-is | network |  | not run | not run |
| ssl | as-is | network wireshark |  | not run | not run |
| strace | cannot | ghidra2 network2 | the-client derives from labtainer.ghidra2 (no Dockerfile in the repository; CentOS chain) and the-server ships a prebuilt x86-64 observer binary; the manual studies x86-64 system call traces | stops at start with the x86_64-only message | not run |
| symkeylab | as-is | firefox |  | not run | not run |
| sys-log | as-is | base |  | not run | not run |
| tcpip | as-is | firefox network network2 wireshark2 |  | not run | not run |
| telnetlab | as-is | base network | first test case | built; started (services started by hand); lab steps; stopped; graded Y/Y/Y | published images; started (services started by hand); lab steps; stopped; graded Y/Y/Y |
| users | as-is | centos.xtra | CentOS 7 base chain builds for arm64 from this branch | built; started 1/1; systemd not running; shell in each container; stopped; gradelab ran | not run |
| vpnlab | as-is | network |  | not run | not run |
| vpnlab2 | as-is | network |  | not run | not run |
| webtrack | small-change | firefox lamp.xtra | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| wireshark-intro | as-is | wireshark2 | first test case (Wireshark GUI) | built; started; Wireshark GUI and tshark step; stopped; graded Y (arm64 grader) | published images; started; Wireshark GUI and tshark step; stopped; graded Y |
| xforge | small-change | firefox lamp.xtra network | CentOS 7 base chain builds for arm64 from this branch; lab not yet built or run | not run | not run |
| xsite | small-change | firefox java lamp.xtra | attacker ships a prebuilt x86-64 echoserv (source and Makefile present): rebuild it; vuln-site needs the CentOS/LAMP chain | not run | not run |
