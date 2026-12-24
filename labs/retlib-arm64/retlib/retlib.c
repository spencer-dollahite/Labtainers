/* This program has a buffer-overflow vulnerability (AArch64). */
/* The task is to exploit it with a return-to-libc chain. */
#define _GNU_SOURCE
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <dlfcn.h>

int bof(FILE *badfile)
{
    char buffer[MY_BUF_SIZE];

    /* The read is not bounded by the size of buffer: a long file overruns it.
       On AArch64 the overrun runs UP past bof's frame into main's frame, so it
       overwrites the return address that main (not bof) will use.  The read is
       larger than the x86 lab because the return-to-libc chain data is placed
       above main's frame. */
    fread(buffer, sizeof(char), 400, badfile);

    return 1;
}

int main(int argc, char **argv)
{
    FILE *badfile;

    /* Information leak.  The program discloses the run-time address of a C-library
       function.  A real target might disclose one through a format-string bug, an
       uninitialized read, or a verbose error; here it is printed directly so the
       lab can focus on the chain.  One library address is enough: every other
       library address is this one plus a fixed offset. */
    void *leak = dlsym(RTLD_DEFAULT, "printf");
    printf("printf@%p\n", leak);
    fflush(stdout);

    badfile = fopen("badfile", "r");
    bof(badfile);

    printf("Returned Properly\n");
    return 1;
}
