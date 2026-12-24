#include <stdio.h>

/* The access code lives here.  It is an initialized global, not a string
 * literal, so a strings(1) scan of the binary will not reveal it -- you must
 * reverse engineer the program to recover it. */
int secret = MAGICCODE;

int main(void)
{
    int n;

    printf("Enter the access code:\n");
    if (scanf("%i", &n) != 1)   /* %i accepts decimal or 0x-prefixed hex */
        return 0;

    if (n == secret)
        printf("EASTER EGG: access granted\n");
    else
        printf("Access denied\n");

    return 0;
}
