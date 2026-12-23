# Lab status on arm64

Status of each lab in `labs/` for native arm64 hosts (e.g., Apple Silicon running an arm64 Linux VM).
The same data is in `lab-status.csv` and `lab-status.json`.  See `README.md` in this directory
for how the framework selects arm64 images and how the base images are built.

Status values:

* **as-is**: the lab's own files need no change.  It runs once arm64 builds of its base images and of
  the lab images exist.  The base images named here (Ubuntu 16.04 and Ubuntu 20.04 chains) build for
  arm64 from this branch.
* **small-change**: a change is needed in the lab or in a base image that this branch does not yet make.
  The reason column says what.  The largest group needs the CentOS 7 base chain (`labtainer.centos`,
  `labtainer.lamp` and their derivatives), which is not ported.
* **cannot**: the lab depends on x86 execution (32-bit or x86-64 exploit semantics, x86-only
  third-party binaries, Wine, an i386 root filesystem) and cannot run natively on arm64.

A lab whose images are not available for arm64 fails at start with a message naming the lab and the
architecture, instead of an exec format error inside a container.

Totals: 89 labs: 41 as-is, 30 small-change (18 of them blocked only on the CentOS chain), 18 cannot.

What "as-is" was checked against is listed in `README.md` (Testing).  A lab marked as-is that was
not built is classified from its Dockerfiles and files; it was not run.

| Lab | Status | Base images | Reason / note |
| --- | --- | --- | --- |
| acl | small-change | centos.xtra | needs the CentOS 7 base chain on arm64 (labtainer.centos.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM; not ported in this branch |
| arp-spoof | as-is | network2 wireshark2 |  |
| backups | small-change | centos.xtra | needs the CentOS 7 base chain on arm64 (labtainer.centos.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM; not ported in this branch |
| backups2 | small-change | centos.xtra network | needs the CentOS 7 base chain on arm64 (labtainer.centos.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM; not ported in this branch |
| bird-bgp | small-change | bird netmon network tap | labtainer.bird compiles BIRD 2.0.7 from a tarball kept outside the repository (zip/); arm64 base image not built |
| bird-ospf | small-change | bird netmon network tap | labtainer.bird compiles BIRD 2.0.7 from a tarball kept outside the repository (zip/); arm64 base image not built |
| buf64 | cannot | base | x86-64 exploit lab: ships x86-64 shellcode (shell.asm) and the manual, exploit and grading assume the x86-64 stack layout |
| bufoverflow | cannot | base | 32-bit x86 exploit lab: programs are built with gcc -m32 and the shellcode, stack layout and addresses are i386; arm64 has no 32-bit x86 execution |
| capabilities | as-is | network |  |
| centos-log | small-change | centos.xtra | needs the CentOS 7 base chain on arm64 (labtainer.centos.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM; not ported in this branch |
| centos-log2 | small-change | centos.xtra | needs the CentOS 7 base chain on arm64 (labtainer.centos.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM; not ported in this branch |
| cgc | cannot | ghidra wireshark | DARPA CGC services and libraries are 32-bit i386 binaries (libcgc.so, libpov.so, i686 compat libraries); base is labtainer.ghidra |
| cyberciege | cannot | wine | runs a Windows x86 program (CyberCIEGE) under Wine with i386 packages; no arm64 Wine in the base distribution |
| db-access | as-is | base mysql network | labtainer.mysql installs mysql-server from the Ubuntu 16.04 archive, which has arm64 packages |
| denyhost | as-is | network |  |
| dhcp-test | as-is | network |  |
| dmz-example | small-change | lamp network | needs the CentOS 7 base chain on arm64 (labtainer.lamp): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM, and labtainer.lamp uses the MySQL community el7 repository (x86_64 only); not ported in this branch |
| dmz-lab | small-change | lamp.xtra network | needs the CentOS 7 base chain on arm64 (labtainer.lamp.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM, and labtainer.lamp uses the MySQL community el7 repository (x86_64 only); not ported in this branch |
| dns | as-is | netmon network network2 tap |  |
| file-deletion | as-is | base |  |
| file-integrity | small-change | centos.xtra | needs the CentOS 7 base chain on arm64 (labtainer.centos.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM; not ported in this branch |
| format64 | cannot | base | x86-64 exploit lab: the manual and grading assume the x86-64 calling convention and address layout |
| formatstring | cannot | base | 32-bit x86 exploit lab (gcc -m32; i386 stack layout and addresses) |
| gdb-cpp | as-is | base2 | debugs C++ source with gdb; any register or address shown in the manual differs on arm64 |
| gdblesson | as-is | base | debugs C source with gdb; any register or address shown in the manual differs on arm64 |
| ghidra | cannot | base ghidra2 | the service under analysis (cadet01) is a 32-bit i386 executable that the server container runs, with i686 compat libraries; labtainer.ghidra2 has no Dockerfile in the repository and derives from the CentOS chain |
| grassmarlin | cannot | wireshark | GrassMarlin 3.2.1 is distributed only as an amd64 .deb with bundled x86-64 native libraries |
| grfics | cannot | base network wine | the hmi container runs a Windows x86 program under Wine (labtainer.wine, i386 packages) |
| httplab | as-is | network |  |
| ida | cannot | base | IDA Free 7.0 is an x86-64 Linux installer (idafree70_linux.run) and the sample is built with gcc -m32 |
| ida2 | cannot | base | IDA Free 7.0 is an x86-64 Linux installer (idafree70_linux.run) and the sample is built with gcc -m32 |
| iptables | as-is | network |  |
| iptables-ics | small-change | firefox wireshark | plc builds OpenPLC_v3 from source (git clone) at image build; build on arm64 not verified |
| iptables2 | as-is | network.ssh2 network2 wireshark2 |  |
| kali-test | cannot | kali metasploitable | victim is labtainer.metasploitable (an i386 Ubuntu 8.04 root filesystem); labtainer.kali derives from kalilinux/kali-linux-docker, which is no longer published; ships an x86-64 geckodriver |
| ldap | as-is | firefox network2 wireshark2 |  |
| ldaptst | small-change | ldap ldap-client | needs the CentOS 7 base chain on arm64 (labtainer.ldap, labtainer.ldap-client): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM; not ported in this branch |
| liveforensics | cannot | fedora:24 | FROM fedora:24, published for amd64 only, plus the CERT forensics x86_64 RPM repository and an x86 memory image workflow |
| local-dns | as-is | network wireshark |  |
| macs-hash | as-is | base |  |
| mariadbtst | small-change | ldap mariadb mariadb-client | needs the CentOS 7 base chain on arm64 (labtainer.ldap, labtainer.mariadb): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM; not ported in this branch |
| metasploit | cannot | kali metasploitable | victim is labtainer.metasploitable (an i386 Ubuntu 8.04 root filesystem of deliberately vulnerable i386 services); labtainer.kali derives from kalilinux/kali-linux-docker, which is no longer published |
| netflow | small-change | wireshark | CMU SiLK is compiled from source at image build (external tarball); build on arm64 not verified |
| network-basics | as-is | network.ssh2 network2 |  |
| nix-commands | as-is | base |  |
| nmap-discovery | as-is | network |  |
| nmap-ssh | as-is | network |  |
| onewayhash | as-is | base |  |
| ossec | small-change | lamp.xtra network.ssh2 | web_server needs the CentOS/LAMP chain; the Atomicorp repository used for ossec-hids must be checked for arm64 packages |
| overrun | as-is | base2 | data-structure overrun in C; offsets shown in the manual may differ on arm64 |
| packet-introspection | as-is | wireshark |  |
| parallel | as-is | base2 |  |
| pass-crack | as-is | base |  |
| pcap-lib | small-change | wireshark | pip installs numpy and matplotlib for Python 2, which have no arm64 wheels and must compile from source at image build; not verified |
| pcapanalysis | as-is | wireshark |  |
| plc | small-change | base network | sys_management ships a prebuilt x86-64 plc executable (plc.c and build.sh are present): rebuild it for arm64 in the Dockerfile or at fixlocal |
| plc-app | small-change | base network | sys_management ships a prebuilt x86-64 plc executable (plc.c and build.sh are present): rebuild it for arm64 in the Dockerfile or at fixlocal |
| plc-forensics | as-is | network wireshark |  |
| plc-forensics-adv | as-is | network wireshark |  |
| plc-traffic | cannot | base firefox netmon tap wireshark | the netmon container installs the amd64-only GrassMarlin .deb; the hmi container also carries prebuilt x86-64 OpenPLC objects |
| printf | cannot | base2 | studies i386 stack contents of printf (gcc -m32) |
| pubkey | as-is | firefox | first test case (Firefox) |
| quantum | small-change | java | none in the lab; labtainer.java is rebuilt from the arm64 labtainer.firefox (Dockerfile now takes the registry argument) |
| radius | small-change | base centos.xtra network | needs the CentOS 7 base chain on arm64 (labtainer.centos.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM; not ported in this branch |
| remote-dns | as-is | network wireshark |  |
| retlibc | cannot | base | 32-bit x86 return-to-libc exploit lab (gcc -m32; i386 calling convention) |
| routing-basics | small-change | lamp network2 | needs the CentOS 7 base chain on arm64 (labtainer.lamp): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM, and labtainer.lamp uses the MySQL community el7 repository (x86_64 only); not ported in this branch |
| routing-basics2 | small-change | lamp network | needs the CentOS 7 base chain on arm64 (labtainer.lamp): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM, and labtainer.lamp uses the MySQL community el7 repository (x86_64 only); not ported in this branch |
| setuid-env | as-is | base | no architecture-specific content found |
| snort | small-change | firefox lamp.xtra network wireshark | needs the CentOS 7 base chain on arm64 (labtainer.lamp.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM, and labtainer.lamp uses the MySQL community el7 repository (x86_64 only); not ported in this branch |
| softplc | small-change | base | OpenPLC is built from source at image build; build on arm64 not verified |
| softplc2 | small-change | base firefox wireshark | hmi ships prebuilt x86-64 OpenPLC build products (hello/build/*.o, .so) that must be removed or rebuilt; pip installs PySide2, which has no Python 2 arm64 wheel (slave-device); OpenPLC builds from source |
| sql-inject | small-change | firefox lamp.xtra | needs the CentOS 7 base chain on arm64 (labtainer.lamp.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM, and labtainer.lamp uses the MySQL community el7 repository (x86_64 only); not ported in this branch |
| ssh-agent | as-is | network |  |
| ssh-tunnel | as-is | base2 network.ssh2 |  |
| sshlab | as-is | network |  |
| ssl | as-is | network wireshark |  |
| strace | cannot | ghidra2 network2 | the-client derives from labtainer.ghidra2 (no Dockerfile in the repository; CentOS chain) and the-server ships a prebuilt x86-64 observer binary; the manual studies x86-64 system call traces |
| symkeylab | as-is | firefox |  |
| sys-log | as-is | base |  |
| tcpip | as-is | firefox network network2 wireshark2 |  |
| telnetlab | as-is | base network | first test case |
| users | small-change | centos.xtra | needs the CentOS 7 base chain on arm64 (labtainer.centos.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM; not ported in this branch |
| vpnlab | as-is | network |  |
| vpnlab2 | as-is | network |  |
| webtrack | small-change | firefox lamp.xtra | needs the CentOS 7 base chain on arm64 (labtainer.lamp.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM, and labtainer.lamp uses the MySQL community el7 repository (x86_64 only); not ported in this branch |
| wireshark-intro | as-is | wireshark2 | first test case (Wireshark GUI) |
| xforge | small-change | firefox lamp.xtra network | needs the CentOS 7 base chain on arm64 (labtainer.lamp.xtra): centos/systemd is published for amd64 only, the base adds an x86-64 /sbin/login and an x86_64 leafpad RPM, and labtainer.lamp uses the MySQL community el7 repository (x86_64 only); not ported in this branch |
| xsite | small-change | firefox java lamp.xtra | attacker ships a prebuilt x86-64 echoserv (source and Makefile present): rebuild it; vuln-site needs the CentOS/LAMP chain |
