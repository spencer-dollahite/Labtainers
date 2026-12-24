#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>

/* A variadic function, so the lab can show how a callee collects its variable
   arguments on AArch64: the first ones come from the general-purpose register
   save area (x0-x7, saved on entry) and the rest from the stack, both reached
   through the va_list structure. */
void show(const char *tag, int count, ...)
{
    va_list ap;
    int i;
    va_start(ap, count);
    for (i = 0; i < count; i++)
        printf("%s[%d] = %d\n", tag, i, va_arg(ap, int));
    va_end(ap);
}

int main(int argc, char *argv[])
{
    char user_input[100];
    int  var1 = 13;
    int  var2 = 21;
    char *str = "my dog has fleas";

    printf("var1 is: %d \n", var1);
    printf("var2 is: 0x%x and str is : %s\n", var2, str);

    /* Ten arguments after the two named parameters: on AArch64 the first of
       them travel in x2-x7 and the rest are passed on the stack. */
    show("n", 10, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110);

    printf("Enter a string:\n");
    scanf("%s", user_input);
    printf(user_input);
    printf("\n");
}
