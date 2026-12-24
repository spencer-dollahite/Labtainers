/* stack.c -- AArch64 buffer overflow lab */

/* This program has a stack buffer-overflow vulnerability.  The task is to
   exploit it by overwriting a saved return address and redirecting control
   into reveal(), a function that is present in the binary but never called
   in the normal flow (a return-to-function, or code-reuse, attack). */

#include <stdlib.h>
#include <stdio.h>
#include <string.h>

/* A maintenance routine left in the program.  Nothing in normal control flow
   calls it, yet it is present in the binary and reads the protected string.
   Redirecting a saved return address here reveals the string without placing
   any code on the stack, so the attack needs no executable stack. */
void reveal(void)
{
    char line[256];
    FILE *f = fopen("/home/ubuntu/.secret", "r");
    if (f != NULL) {
        while (fgets(line, sizeof(line), f) != NULL)
            fputs(line, stdout);
        fclose(f);
    }
    fflush(stdout);
    exit(0);
}

int bof(FILE *badfile)
{
    char buffer[BUFFER_SIZE];

    /* Buffer-overflow vulnerability: the read length (1000) is not bounded
       by the size of buffer, so a crafted badfile overruns buffer and the
       saved frame record that bof's caller (main) restores before it returns. */
    fread(buffer, sizeof(char), 1000, badfile);

    return 1;
}

int main(int argc, char* argv[])
{
    FILE *badfile;

    badfile = fopen("badfile", "r");
    bof(badfile);

    printf("Returned Properly\n");
    fclose(badfile);
    return 1;
}
