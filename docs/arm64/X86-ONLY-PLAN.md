# Labs available for x86_64 only: why, and how arm64 can cover the same material

This document accompanies the arm64 port (issue #298) and the arm64 lab-versions effort
(issue #299).  The port classified 18 labs in \`labs/\` as x86_64 only and lists them in
\`config/x86-only-labs.txt\`; on an arm64 host the lab start stops before any pull with the
one-line reason there.  This document records, for each of the 18, why it is x86_64 only
(verified by reading the lab, not only the one-line reason), what it teaches, and the
route by which arm64 hosts can be given the same material.  It then ranks the 18 by
teaching value against effort and records implementation status.

## Background: what changes on AArch64

The 18 fall into families whose x86 dependence is of different kinds.  The memory-corruption
family (bufoverflow, buf64, formatstring, format64, retlibc, printf) teaches exploitation
against a concrete instruction set, calling convention and stack layout; the exercise is real
only against the architecture the student actually runs.  On AArch64 the relevant facts differ
from x86 and must be rewritten, not paraphrased:

* There is no 32-bit mode to select; AArch64 has a single 64-bit model.  \`gcc -m32\` does not
  exist.  A single AArch64 lab therefore covers the material of both the 32-bit (bufoverflow,
  formatstring) and the 64-bit (buf64, format64) x86 members of its family: on ARM they are one
  lab.
* The return address of a non-leaf function is spilled to the stack.  AArch64 holds the return
  address in the link register x30; a function that itself makes calls (e.g. one that calls
  \`strcpy\`) saves x29/x30 to its stack frame on entry (\`stp x29, x30, [sp, #-N]!\`) and reloads
  them in its epilogue (\`ldp x29, x30, [sp], #N\`) before \`ret\`.  Overwriting the saved x30 in
  that frame therefore does control where the vulnerable function returns, as the saved return
  address does on x86 (ARM AAPCS64; ARMv8-A frame conventions).  A leaf function that keeps the
  return address only in x30 has nothing on the stack to overwrite, so the lab's vulnerable
  function is deliberately non-leaf.
* Arguments to a syscall are passed in x0-x5 with the syscall number in x8 and \`svc #0\`, not on
  the stack via \`int 0x80\`.  \`execve\` is syscall 221 on AArch64.  Shellcode and the register
  setup for a return-to-libc chain are entirely different from x86 and are written fresh.
* ASLR, stack-protector and executable-stack switches are the same kernel/gcc controls the x86
  lab uses (\`kernel.randomize_va_space\`, \`-fno-stack-protector\`, \`-z execstack\`); they are kept.

The reverse-engineering and tool families (ghidra, ida, ida2, strace, metasploit, kali-test,
grassmarlin, plc-traffic, liveforensics) depend not on x86 exploit semantics but on a specific
program being an x86 binary or an x86-only base image.  Where the tool itself runs on arm64
(Ghidra is Java; radare2/rizin, strace, nmap, tshark build for arm64) the route is to supply an
arm64 target or an arm64-capable substitute of equivalent teaching value.  Three labs
(cgc, cyberciege, grfics) run bodies of x86/Windows binaries that have no arm64 form; they stay
x86_64 only, and this document says what an arm64 lab of similar material would be.

Sources relied on, cited where used below: the SEED project lab write-ups that these Labtainers
labs derive from (Du, Syracuse University); the ARM Architecture Procedure Call Standard for the
64-bit architecture (AAPCS64) and the ARMv8-A instruction set for the calling convention, frame
layout and syscall interface; the Linux \`unistd\` syscall tables for the aarch64 numbers; and the
public shellcode-pattern knowledge for AArch64 \`execve("/bin/sh")\`.  No exploit write-up is copied
verbatim; AArch64 code and manual text in the implemented labs is original.

## Routes

* **(a) same lab, architecture-neutral or dual-architecture** - the dependency is incidental; the
  smallest change makes the one lab id build and grade on both architectures, and it is removed
  from \`config/x86-only-labs.txt\`.
* **(b) AArch64 sibling with the same objectives** - the exercise is inherently
  architecture-specific; a new lab id (\`<lab>-arm64\`) carries AArch64 code, addresses, manual and
  grading.  The x86 lab's x86-only message is updated to name the sibling.
* **(c) substitute tool or target** - an arm64-capable tool or target of equivalent teaching value
  replaces an x86-only one.
* **(d) leave x86_64 only** - no arm64 form of the content exists; the entry records what an arm64
  lab of similar material would be.

## Summary and ranking

Ranked by teaching value against effort (1 = do first).  "Covers" names the x86 lab(s) whose
material the arm64 work reproduces.

| Rank | Lab(s) | Why x86_64 only (verified) | Teaches | Route | arm64 artifact | Status |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | strace | the-client's base \`labtainer.ghidra2\` has no Dockerfile (CentOS chain, Ghidra only for an optional step); the shipped x86-64 \`observer\` is rebuilt from \`ob.c\` per-arch at fixlocal, so it is not actually a blocker | dynamic analysis: read a program's syscalls with strace to find a UDP port, confirm with a probe | (a) | same \`strace\` lab, rebased to \`network2\` | IMPLEMENTED |
| 2 | bufoverflow, buf64 | \`gcc -m32\`, i386/x86-64 shellcode, x86 stack layout and addresses, setuid-root \`stack\` | stack buffer overflow: shellcode, NOP sled, overwrite the saved return address, defeat/observe ASLR + StackGuard + NX | (b) | \`bufoverflow-arm64\` (one 64-bit lab covers both) | IMPLEMENTED |
| 3 | formatstring, format64 | \`gcc -m32\`, i386 \`printf\` stack layout, x86 addresses | format-string vulnerability: leak stack/heap with \`%x\`/\`%s\`, write with \`%n\`, role of ASLR | (b) | \`formatstring-arm64\` (one lab covers both) | IMPLEMENTED |
| 4 | retlibc | \`gcc -m32\`, i386 calling convention (args on the stack) | return-to-libc / code reuse into \`system("/bin/sh")\` on a set-uid-root target | (b) | \`retlib-arm64\` (x0-loading + chainable-call gadgets; \`setuid(0); system("/bin/sh")\` chain; ASLR defeated by an in-program libc-address leak) | IMPLEMENTED |
| 5 | printf | \`gcc -m32\`; studies the i386 \`printf\` stack frame under gdb | how a variadic function reads its arguments; AArch64 passes them in x0-x7 then on the stack | (b) | \`printf-arm64\` (gdb study of x0-x7 arg registers + stack spill + va_list) | IMPLEMENTED |
| 6 | ghidra | the analysed service (cadet01) is an i386 ELF with i686 compat libraries; base \`labtainer.ghidra2\` has no Dockerfile | static reverse engineering of a compiled binary | (c) | \`reversing-arm64\` (radare2 static RE of an aarch64 ELF: recover a hidden access code, trigger the easter egg) | IMPLEMENTED |
| 7 | ida, ida2 | IDA Free 7.0 is an x86-64 Linux installer; sample built with \`gcc -m32\` | the lossy nature of compilation; reversing a compiled binary | (c) | covered by \`reversing-arm64\` (same radare2 RE objective; one lab serves ghidra + ida + ida2) | IMPLEMENTED |
| 8 | metasploit | victim is \`labtainer.metasploitable\` (i386 Ubuntu 8.04 rootfs); \`labtainer.kali\` from a withdrawn image | exploitation workflow: scan, select exploit, get a session | (c) | arm64 attacker (kali/metasploit arm64) + an arm64-buildable vulnerable target | PLANNED |
| 9 | kali-test | victim is a 32-bit x86 system image; kali base withdrawn | basic attacker-tooling smoke on Kali | (c) | as metasploit; a thin arm64 attacker check | PLANNED |
| 10 | grassmarlin, plc-traffic | GrassMarlin ships only as an amd64 .deb with x86-64 native libraries; plc-traffic also carries prebuilt x86-64 OpenPLC objects | ICS/SCADA passive network discovery; view PLC (Modbus) traffic | (c) | an arm64 passive viewer (tshark/Zeek Modbus) over the same PLC traffic | PLANNED |
| 11 | liveforensics | \`FROM fedora:24\` (amd64 only) + the CERT forensics x86_64 RPM repo; x86 memory-image workflow | live-system forensic triage | (c) | arm64 base + arm64 forensics tools (Volatility3 on an arm64 capture) | PLANNED |
| 12 | cgc | 200+ DARPA Cyber Grand Challenge services are 32-bit i386 binaries (libcgc/libpov, i686 libs) | breadth of vulnerability classes across many small services | (d) leave x86 only | a curated small set of arm64-built vulnerable services would be the sibling | NOT PLANNED |
| 13 | cyberciege | CyberCIEGE is a Windows x86 program run under Wine (i386 packages; no arm64 Wine in base) | security policy / economics decision-making via the game | (d) leave x86 only | no arm64 build of the game exists; a tabletop/policy exercise would be the nearest sibling | NOT PLANNED |
| 14 | grfics | the hmi runs a Windows x86 operator station under Wine (\`labtainer.wine\`, i386) | ICS visualisation + attacking a simulated plant | (d) leave x86 only | the Modbus/plant simulation could be re-bodied on arm64, but the Wine HMI cannot; sibling = a headless-HMI ICS attack lab | NOT PLANNED |

## Per-lab detail

### strace - route (a), IMPLEMENTED
Two containers on a LAN.  the-server runs \`observer\`, a UDP service that binds a port derived
from a seeded \`srand\`; the-client has a copy of the \`observer\` source-built binary.  The student
runs \`strace ./observer\` on the client, watches it open \`/var/run/config.txt\` (absent on the
client) and fail, creates that file, re-runs, and reads the port out of the \`bind\` syscall's
sockaddr before the program's hostname check exits it; then \`./sendudp.py <port>\` to the server
returns "Yup, that is the port number!".  Grading counts \`strace\` invocations in bash history and
checks the probe's reply.  None of this depends on the instruction set: strace decodes \`bind\` the
same on aarch64, and both \`observer\` binaries are already rebuilt from \`ob.c\` at fixlocal, so the
lab is architecture-neutral once its base builds.  **Verified x86_64 dependence was incidental**:
the only real blocker was the-client's base image \`labtainer.ghidra2\`, which has no Dockerfile in
the repository and belongs to the CentOS chain; Ghidra was used only by the optional "Extra"
section of the manual.  The change rebases the-client to \`labtainer.network2\` (Ubuntu 20.04,
builds for arm64), installs strace/gcc/file/nmap/radare2, drops the Ghidra launcher, and rewords
the optional Extra to use radare2 for the same static-analysis point.  The shipped stale x86-64
\`observer\` is removed (fixlocal rebuilds it).  Removed from \`config/x86-only-labs.txt\`.

### bufoverflow (+ buf64) - route (b), IMPLEMENTED as bufoverflow-arm64
The SEED stack-overflow lab: a set-uid-root \`stack\` reads a \`badfile\` into a fixed buffer via
\`strcpy\`; the student crafts the file so the overwritten return address lands in a NOP sled
leading to \`execve("/bin/sh")\` shellcode, with ASLR disabled (then observes brute force with ASLR
on), \`-fno-stack-protector\` and \`-z execstack\`.  Because \`stack\` is set-uid root, the injected
shell runs as root: the objective is **privilege escalation by injected code**.  \`buf64\` is the
same lab with a 64-bit program and x86-64 shellcode.

The implemented \`bufoverflow-arm64\` teaches **control-flow hijack by code reuse (ret2win)**, not
injected shellcode: a length-based overflow overwrites the saved \`x30\` that the non-leaf \`bof\`
restores, redirecting the return into \`reveal()\` -- a function present in the binary but never
called in normal flow -- which reads and prints a protected secret.  The program is built non-PIE
so \`reveal()\`'s address is fixed (ASLR-independent), no executable stack is needed, and the
exploit changes no host setting.  Grading (\`code_exec\`, \`stack_protect\`) proves 2/2 natively
through gradelab (grader2, run 51488053508).  It covers the control-flow-hijack and
stack-protector material of both bufoverflow and buf64.

\paragraph{Deviation from upstream (for the owner to accept).}

* **What upstream teaches:** inject machine code onto the stack and run it; because \`stack\` is
  set-uid root, the payload is a root shell.  Two ideas: (i) shellcode injection into a writable,
  executable stack, and (ii) privilege escalation via the set-uid target.
* **What the arm64 sibling teaches:** control-flow hijack without injected code -- overwrite the
  saved return address and redirect into existing code (ret2win / code reuse).  It keeps the
  overflow, the saved-return-address overwrite, \`-fno-stack-protector\` vs the stack protector, and
  the ASLR discussion.  It does **not** teach shellcode injection or the set-uid root shell; the
  privilege objective moves to \`retlib-arm64\` (return-to-libc into \`system("/bin/sh")\`).
* **Why injection was dropped (evidence, run 51483565005):** on AArch64 the stack can be made
  writable and executable -- with \`-z execstack\` the program headers show \`GNU_STACK=RWE\` and
  \`/proc/self/maps\` shows the stack \`rwxp\` -- and the lab container applies no seccomp/AppArmor/NX
  confinement (Seccomp 0, AppArmor unconfined, NoNewPrivs 0, kernel 6.8).  So injection does not
  fail on an NX policy.  It fails because the AArch64 data and instruction caches are not coherent:
  code written as data (as an overflow writes it) is not guaranteed to be fetched as instructions
  until the line is cleaned to the point of unification and the I-cache line invalidated
  (\`dc cvau; ic ivau\`, i.e. \`__builtin___clear_cache\`).  In the experiment a stub copied to a stack
  buffer and called, a stub reached by a return-address overwrite, and a stub in an
  \`mmap(PROT_READ|WRITE|EXEC)\` page each **ran with \`__builtin___clear_cache\` and each took SIGILL
  without it**.  An unassisted buffer overflow performs no such flush, so injected stack shellcode
  cannot be relied on to execute.  On x86 the caches are coherent, which is why upstream's
  inject-and-run works there.
* **What teaching injection on AArch64 would require:** a vulnerable program that itself flushes
  the instruction cache over the attacker's bytes after copying them -- a JIT-style
  "copy bytes -> \`__builtin___clear_cache(buf, buf+n)\` -> call buf" routine.  This is exactly how
  real AArch64 injection targets behave (JIT engines, which legitimately write then execute code),
  so an injection lab on AArch64 is honest only against such a target, not against an ordinary
  \`strcpy\` victim.
* **Recommendation:** keep \`bufoverflow-arm64\` as ret2win (the honest lesson for an ordinary
  overflow on AArch64), and consider a SEPARATE optional advanced task built around a JIT-style
  flush-then-execute victim to teach injection where it genuinely applies.  Not implemented here:
  it is a distinct program and manual, and would be added only once it is small and proven natively
  (per the standing rule).  Deferred for the owner's decision.

Native-only to prove (real ASLR, interactive capture); see the testing notes.

### buf64 - folded into bufoverflow-arm64
AArch64 is 64-bit, so the distinct "64-bit version" the x86 lab needs does not exist as a separate
case; \`bufoverflow-arm64\` is the 64-bit lab.  No separate \`buf64-arm64\`.

### formatstring (+ format64) - route (b), IMPLEMENTED as formatstring-arm64
\`vul_prog\` calls \`printf(user_input)\` with no format; a heap secret is leaked with \`%x\`/\`%s\` and
can be modified with \`%n\`.  x86 dependence is the i386 stack layout the format specifiers walk
and the printed addresses.  On AArch64 the first several variadic arguments arrive in registers
(x0-x7 / the AArch64 \`va_list\`), so the "Nth %x reaches the value" count and the \`%n\` target
differ and are rewritten; the vulnerability and defenses (ASLR, FORTIFY) are the same.  One lab
covers formatstring and format64.

The implemented lab keeps upstream's grading verbatim.  ASLR is controlled per process
(`setarch $(uname -m) -R ./vul_prog`) and, for the ASLR-on attack, through a single-run helper
`attack.py` that reads the address the program prints and attacks in the same run, so the leak
and the `%n` write land with ASLR left on and no host setting is touched.  gradelab proves 4/5
goals natively (`crash`, `modify_value`, `modify_specific`, `leaked_secret`; run 51507341786).
The fifth, `leaked_no_scanf`, gates on the host-wide ASLR being off (read through `precheck`);
because this lab changes no host setting it is left not-automated, and the manual says so.

### format64 - folded into formatstring-arm64
As buf64: no separate 64-bit case on AArch64.

### retlibc - route (b), IMPLEMENTED as retlib-arm64
Return-to-libc into \`system("/bin/sh")\` on a set-uid-root target, the privilege objective of
upstream \`retlibc\`.  On x86 the student overwrites the saved return address with \`system\`, a fake
return, and the address of \`"/bin/sh"\`, which \`system\` finds as its stack argument (i386 passes
arguments on the stack).  On AArch64 the first argument is in x0, so a plain overwrite of the
return target with \`system\` does not pass the string; the sibling teaches the AArch64 calling
convention and a short gadget chain that loads x0 before the call.

What the sibling teaches, concretely:
- The AArch64 return mechanism (saved x30 restored by \`ldp x29,x30,[sp],#F; ret\`), and that, as in
  \`bufoverflow-arm64\`, the forward overflow reaches *main*'s saved x30, not \`bof\`'s.
- Three library gadgets, found by scanning libc: **Q** \`ldr x1,[sp,#0x18]; mov x0,x1; ldp x29,x30,[sp],#0x20; ret\`
  (load the function to call), **G** \`ldr x0,[sp,#0x18]; ldp x29,x30,[sp],#0x20; ret\` (load the
  argument), **C** \`blr x1; ...; ldp x29,x30,[sp],#0x20; ret\` (call, then return into the next
  stage so a second call can follow).
- A two-call chain \`setuid(0); system("/bin/sh")\`.  The first call makes the real uid 0 so the
  spawned shell keeps root; the chainable call gadget C makes the second call reachable.
- Finding \`system\`/\`setuid\`/\`"/bin/sh"\` and the gadgets by their fixed library offsets
  (\`readelf\`/\`strings\`/\`objdump\`); the image pins the libc build so the offsets are stable.

Deviation from upstream, and why (factual):
- **Per-process ASLR control does not work on a set-uid binary.**  The coordinator's initial plan was
  "per-process ASLR control only" (\`setarch -R\`).  That is impossible for a set-uid target: the
  kernel marks a set-uid exec AT_SECURE and ignores the \`ADDR_NO_RANDOMIZE\` personality that
  \`setarch -R\` sets, so libc is still randomized.  Verified on the x86_64 dev box (same
  architecture-independent kernel logic): a set-uid-root program that prints its libc mapping base
  reported a *different* base on each run even under \`setarch $(uname -m) -R\` (e.g. \`0x74093e800000\`
  vs \`0x717ce9a00000\`), while a non-set-uid build under \`setarch -R\` is stable.  So setuid and
  per-process-ASLR-off cannot both hold.
- **Resolution: an in-program information leak**, like the \`formatstring-arm64\` sibling's live-address
  approach.  \`retlib\` discloses the run-time address of one libc function (\`printf\`, via \`dlsym\`);
  the exploit recovers the library base from it (base = disclosed - known offset) and computes every
  other address.  This defeats ASLR for the run with **no host-wide change** (\`kernel.randomize_va_space\`
  is left as the host has it), which the lab honors.  A disclosed address is a common real technique.
- **Same-run delivery.**  Because the base differs each run, the overflow must be supplied only after
  the leak is read, within the same process.  \`retlib\` reads its overflow from the file \`badfile\`
  (upstream reads a file too); the exploit makes \`badfile\` a named pipe (\`mkfifo\`) so it can read the
  leak, compute the base, then write the chain into the pipe.  The root shell reads its own stdin,
  fed separately (reading the chain from stdin instead would let C stdio over-read the pipe and
  starve the shell -- observed and avoided).
- **No \`fclose\` after \`bof\`, and a 400-byte read.**  On AArch64 the hijack fires at *main*'s return,
  after any post-\`bof\` statement; a use of the overwritten file handle would fault first, so the
  program does not \`fclose\` after \`bof\`.  The read is larger than upstream's 80 bytes because the
  chain data sits above \`main\`'s frame.
- \`/bin/sh\` is linked to \`zsh\` (as upstream) as a safeguard; the \`setuid(0)\` first call is what
  actually keeps root regardless of the shell.

Validated under aarch64 emulation (control flow, leak, base recovery, gadget scan, chain, root shell
running \`id\`) across \`MY_BUF_SIZE\` 12-52; the self-locating exploit adapts to the parameterized
buffer size and to each run's library base.  The set-uid privilege elevation itself is honored only
on real hardware (QEMU user-mode ignores the set-uid bit), so it is confirmed on the native arm64
runner through gradelab: run 51517764725, PASS graded, goals 1/1 (got_root).  The non-root ubuntu
user ran exploit.py, which recovered the randomized native library base from the disclosed printf
address (host ASLR=2, unchanged), and the setuid(0); system("/bin/sh") chain produced
uid=0(root) gid=1000(ubuntu); the solution hook printed RETLIB_SOLVED.

### printf - route (b), IMPLEMENTED as printf-arm64
Studies, under gdb, how \`printf\` reads its arguments.  On x86 (upstream) the arguments are on the
stack; on AArch64 the first eight integer/pointer arguments are in registers x0-x7 and only the rest
spill to the stack.  The sibling \`printTest.c\` keeps upstream's \`var1\`/\`var2\`/\`str\` printfs and
adds a variadic function \`show(tag, count, ...)\` called with ten integers, so the student sees both
register and stack arguments and can inspect a \`va_list\` (the AArch64 \`__va_list\` struct:
\`__stack\`, \`__gr_top\`, \`__gr_offs\`).  A \`gdbcmds\` script breaks at \`printf\` and \`show\`, prints
x0-x7 and the format string at each call, and quits before \`scanf\` (so it needs no input).  The
user-supplied-format line (\`printf(user_input)\`) is kept as the bridge to \`formatstring-arm64\`:
on AArch64 the "extra" conversions read x1-x7 then the stack.  Graded as upstream printf is, on the
student's gdb session output (\`gdb.stdout\` line count); no exploitation, a gdb/calling-convention
lab.  gdb runs natively in the container (QEMU user-mode has no ptrace, so this lab is validated on
the native arm64 runner, not under emulation).  PROVEN: run 51520157671, PASS graded, goals 1/1
(observed), solved (PRINTF_SOLVED); gdb on real arm64 showed x1=0xd=var1 at the first printf, x2 ->
"my dog has fleas" at the second, and x2-x7 = 101-106 at show() entry.  (The initial run graded 0/1
because upstream's value_sum/LINE_COUNT is not a boolean pass; switched to a boolean goal.)

### ghidra / ida / ida2 - route (c), IMPLEMENTED as reversing-arm64
One new lab, \`reversing-arm64\`, serves all three upstream reverse-engineering labs (ghidra, ida,
ida2); their shared objective is reversing a compiled binary to recover a hidden value.  The tool
is \`radare2\` rather than Ghidra or IDA: it runs entirely at the command line (no X11, no GUI
automation for the native proof), is apt-installable on arm64, and is the pragmatic choice the
directive allowed ("Ghidra or rizin").  The upstream ghidra lab's blockers (the i386 \`cadet01\`
sample, the \`labtainer.ghidra2\` CentOS base with no Dockerfile, the x86-64-only IDA installer, the
\`-m32\` sample) are all moot here: a single-container lab on \`labtainer.base2\` compiles its own
aarch64 target at fixlocal.

The target \`cadet\` guards an "easter egg" behind a numeric access code stored as an initialized
global (\`int secret\`), not a string literal, so \`strings\` does not reveal it; the code is
randomized per student by parameterization.  The student analyzes the binary with radare2
(\`aaa\`, \`afl\`, \`pdf @ main\` to find the comparison against \`obj.secret\`, then \`pv4 @ obj.secret\`
to read the value), and feeds the recovered code to the program (\`scanf("%i")\` accepts the hex
radare2 prints, or decimal).  The AArch64 angle is the \`adrp\`/\`add\`/\`ldr\` sequence that loads the
global's address and value.  Built \`-no-pie -O0\` so the disassembly is stable.  Graded on a
boolean: the captured output contains the "EASTER EGG" line, which the program emits only for the
correct code.  The solution (and steps) recover the code with radare2 and a binutils (\`objdump\`
\`.data\`) fallback for radare2-version robustness, then trigger the egg.  PROVEN: run 51522038923, PASS graded, goals 1/1 (found_egg), solved
(REVERSING_SOLVED).  On real arm64 the target is an "ELF 64-bit LSB executable, ARM aarch64"; radare2
(Ubuntu focal) named the load "obj.secret" and annotated it "[0x411040:4]=0x1e1c885"; the recovered
code (randomized per student) fed to the program produced "EASTER EGG: access granted".

### metasploit - route (c), PLANNED
Attacker is \`labtainer.kali\`; victim is \`labtainer.metasploitable\`, an i386 Ubuntu 8.04 root
filesystem of deliberately vulnerable services.  Neither has an arm64 form as shipped.  Route:
an arm64 attacker image (Kali/Metasploit publish arm64) and a small arm64-buildable vulnerable
target (e.g. a known-vulnerable service version built from source), so the scan -> exploit ->
session workflow is preserved.  Higher effort: a new vulnerable target must be curated.

### kali-test - route (c), PLANNED
A thin "is the attacker toolchain present" lab against the same i386 victim; ships an x86-64
geckodriver.  Route folds into the metasploit work: an arm64 attacker image and an arm64 target.

### grassmarlin / plc-traffic - route (c), PLANNED
GrassMarlin 3.2.1 is an amd64-only .deb with bundled x86-64 native libraries; it does not run on
arm64.  plc-traffic also carries prebuilt x86-64 OpenPLC objects.  The teaching is passive
discovery of ICS hosts and viewing PLC (Modbus/TCP) traffic.  Route: keep the PLC/HMI traffic
generation (OpenPLC builds from source for arm64) and substitute an arm64-capable passive viewer
(tshark with Modbus dissection, or Zeek) for GrassMarlin's topology view.  Higher effort: the
topology visualisation GrassMarlin gives is not reproduced one-for-one.

### liveforensics - route (c), PLANNED
\`FROM fedora:24\` (amd64 only) plus the CERT forensics x86_64 RPM repository, over an x86 memory
image.  Route: an arm64 base (recent Fedora/Ubuntu arm64) with arm64-capable forensic tools
(Volatility3 is Python and runs on arm64 against an arm64 capture; sleuthkit builds for arm64).
The captured image must be an arm64 one.  Higher effort: the capture and its symbols must be
rebuilt for arm64.

### cgc - route (d), NOT PLANNED
The DARPA Cyber Grand Challenge corpus is 200+ services compiled as 32-bit i386 CGC binaries
against libcgc/libpov with i686 compatibility libraries; there is no arm64 build of the corpus.
Leave x86_64 only.  An arm64 lab of similar spirit would be a small, curated set of deliberately
vulnerable services built for arm64, which is effectively new content rather than a port and
overlaps the exploit family above.

### cyberciege - route (d), NOT PLANNED
CyberCIEGE is a Windows x86 game run under Wine; there is no arm64 build and no arm64 Wine in the
base distribution for i386 Windows binaries.  Leave x86_64 only.  Its material (security-policy
and economics decision-making) is not instruction-set bound, but reproducing it on arm64 would
mean a different artifact entirely, not a port.

### grfics - route (d), NOT PLANNED
The GRFICS operator station (hmi) is a Windows x86 program under Wine.  The plant/Modbus
simulation could be re-bodied on arm64, but the Wine HMI cannot.  Leave x86_64 only.  The nearest
arm64 sibling would be a headless-HMI ICS attack lab reusing the plant simulation, which is new
work rather than a port.

## Implementation status

* strace: implemented (route a).  See the commit and the testing record.
* bufoverflow-arm64: implemented (route b), covers bufoverflow and buf64.
* Others: planned as above, in rank order.
