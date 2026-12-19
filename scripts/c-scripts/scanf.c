#!/usr/bin/env crun
/* #!/usr/bin/env crun -d */

/* https://www.zetcode.com/clang/scanf/ */

/* echo 0.5 | scanf.c */

#include <stdio.h>

int main(void) {

    double price;
    double total = 0.0;
    int items = 0;

    /* while (scanf("%s %d:%d", &price) == 1) { */
    while (scanf("%lf", &price) == 1) {
        total += price;
        items++;
    }

    if (ferror(stdin)) {
        perror("stdin");
        return 1;
    }

    if (!feof(stdin)) {
        fprintf(stderr, "stopped at bad input after %d items\n", items);
    }

    printf("%d items, total %.2f\n", items, total);

    return 0;
}
