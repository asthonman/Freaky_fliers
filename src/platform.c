#include "ff/platform.h"

#include <stdio.h>

static int dir_has_xbe(const char *root) {
    char path[512];
    FILE *f;
    if (!root) {
        return 0;
    }
    snprintf(path, sizeof path, "%s/default.xbe", root);
    f = fopen(path, "rb");
    if (!f) {
        return 0;
    }
    fclose(f);
    return 1;
}

int ff_platform_boot(const FfBootInfo *info) {
    if (!info) {
        fprintf(stderr, "missing boot info\n");
        return 2;
    }

    printf("freaky_fliers: host build only\n");
    printf("Retail code is not in this repo. Three console ISAs are not one binary.\n");
    if (!dir_has_xbe(info->xbox_root)) {
        printf("No %s/default.xbe. Keep the disc you own under dumps/ and run tools/run_xbox.sh.\n",
               info->xbox_root);
    } else {
        printf("Found a local XBE. tools/run_xbox.sh can lift it with a sibling xboxrecomp checkout.\n");
        printf("The playable exe is that toolkit's game template, not this process.\n");
    }
    printf("PS2 and GameCube images are reference only. See README.md.\n");
    (void)info->argc;
    (void)info->argv;
    return 0;
}
