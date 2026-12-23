Labtainers arm64 appliance
==========================

An Ubuntu 24.04 arm64 virtual machine with the default Ubuntu (GNOME) desktop and Labtainers
installed, for Apple Silicon Macs.  It mirrors the stock Labtainers x86 appliance: user
"student", Labtainers in ~/labtainer, and a terminal that opens in the labtainer-student
directory at login.

  Login:     student / password123   (the stock appliance's credentials; logged in at boot)
  Defaults:  4 CPUs, 8 GB memory, 60 GB disk (thin), NAT networking, shared clipboard

Files
  labtainer-arm64.utm.zip   UTM bundle
  labtainer-arm64.ova       VirtualBox (7.1 or later, Apple Silicon) appliance
  *.sha256                  checksums:  shasum -a 256 -c labtainer-arm64.ova.sha256

UTM
  1. Unzip labtainer-arm64.utm.zip and double-click labtainer-arm64.utm (or File > Open in UTM).
  2. Start the VM.  The bundle sets: Virtualize (QEMU, aarch64), Emulated VLAN network (NAT),
     clipboard sharing on, display card virtio-gpu-pci (no GPU acceleration) with dynamic resolution.
     Keep a display card WITHOUT "GL" in its name: the GNOME desktop draws in software.

VirtualBox
  1. File > Import Appliance, choose labtainer-arm64.ova, import.
  2. Start the VM.  The appliance sets: NAT, bidirectional shared clipboard, VMSVGA display,
     EFI, VirtIO SCSI disk.  The Guest Additions are installed in the VM.

Using it
  In the terminal that opens:    labtainer <labname>      e.g.  labtainer telnetlab
                                 stoplab <labname>
  Labs available for arm64 and those that cannot run on arm64 are listed in
  ~/labtainer/trunk/docs/arm64/LAB-STATUS.md.  A lab without arm64 images stops with a
  message that says so.

  Lab images for arm64 are not yet published in a public registry.  The images shipped inside
  this appliance are loaded into Docker at the first boot (allow a few minutes before the first
  lab start); "docker images" lists them.

  Do NOT run update-labtainer.sh in this appliance: it would replace the arm64-capable
  framework with the current x86-only release.

Differences from the stock x86 appliance
  - The desktop session runs on X11 instead of Wayland (the clipboard agents need it).
  - Firefox is Mozilla's package instead of the Ubuntu snap.
  - labtainer.config sets ARM64_REGISTRY.
