/* A tiny calculator.
 *   arithmetic add 2 3    prints 5
 *   arithmetic sub 10 3   prints 7
 */
#include <stdio.h>    /* printf */
#include <stdlib.h>   /* atoi: turns text like "42" into the number 42 */
#include <string.h>   /* strcmp: compares two pieces of text */

int main(int argc, char *argv[])
{
    /* argv[0] is the program name, then: operation, first number, second number */
    if (argc != 4) {
        printf("Usage: %s add|sub NUMBER NUMBER\n", argv[0]);
        return 1;   /* a non-zero exit code means "something went wrong" */
    }

    int a = atoi(argv[2]);
    int b = atoi(argv[3]);

    if (strcmp(argv[1], "add") == 0) {
        printf("%d\n", a + b);
    } else if (strcmp(argv[1], "sub") == 0) {
        printf("%d\n", a - b);
    } else {
        printf("Unknown operation: %s (use add or sub)\n", argv[1]);
        return 1;
    }
    return 0;       /* exit code 0 means "success" */
    
}
