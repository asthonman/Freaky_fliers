#ifndef FF_PLATFORM_H
#define FF_PLATFORM_H

/* One process, one ISA: the host.
 * Retail Xbox (x86), PS2 (R5900), and GameCube (PowerPC) builds are not
 * combined by linking. This executable is the shared PC entry. A lifted
 * Xbox image is built by a local xboxrecomp game template and is not in git.
 */

typedef struct FfBootInfo {
    const char *xbox_root;
    int argc;
    char **argv;
} FfBootInfo;

int ff_platform_boot(const FfBootInfo *info);

#endif
