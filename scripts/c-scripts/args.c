#!/usr/bin/env -S crun
/* #!/usr/bin/env -S crun -d */

/* https://stackoverflow.com/q/5157337 */

#include <stdio.h>

int main(int argc, char **argv)
{
    for (int i = 0; i < argc; ++i)
    {
        printf("argv[%d]: %s\n", i, argv[i]);
    }
}