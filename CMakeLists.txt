cmake_minimum_required(VERSION 3.16)
project(freaky_fliers C)

add_executable(freaky_fliers
    src/main.c
    src/platform.c
)

target_include_directories(freaky_fliers PRIVATE include)
target_compile_features(freaky_fliers PRIVATE c_std_11)

# Do not glob src/recomp/gen here. xboxrecomp's generated C calls that
# toolkit's runtime and is built from its templates/new-game project.
# Those objects are also a derivative of the retail binary; keep them untracked.
