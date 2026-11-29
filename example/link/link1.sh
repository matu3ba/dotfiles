#!/usr/bin/env sh
set -eu

CFLAGS="-std=c99 -Wall -Wextra -Werror"

# 1. Simple static library example
gcc "$CFLAGS" -c func_dep.c -o func_dep.o
gcc "$CFLAGS" -c bar_dep.c -o bar_dep.o
gcc "$CFLAGS" -c simplemain.c -o simplemain.o

# Manually creating static library on Linux (.a)
ar rcs libsimplefunc.a func_dep.o bar_dep.o
# Link order matters: simplemain.o depends on libsimplefunc.a, so libsimplefunc.a comes AFTER
gcc simplemain.o -L. -lsimplefunc -o simplemain

# 2. Circular static library example
gcc "$CFLAGS" -c func_dep.c -o func_dep.o
gcc "$CFLAGS" -c bar_dep.c -o bar_dep.o
gcc "$CFLAGS" -c frodo_dep.c -o frodo_dep.o

ar rcs libfunc_dep.a func_dep.o frodo_dep.o
# Either repeat the archive or wrap in --start-group/--end-group to resolve circular dependencies:
gcc simplemain.o bar_dep.o -Wl,--start-group libfunc_dep.a -Wl,--end-group -o circularmain
