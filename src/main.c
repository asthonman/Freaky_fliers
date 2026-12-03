#include "ff/platform.h"

#include <stdio.h>

int main(int argc, char **argv) {
    const FfBootInfo info = {
        .xbox_root = "dumps/xbox",
        .argc = argc,
        .argv = argv,
    };
    return ff_platform_boot(&info);
}
