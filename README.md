# cinit

start a new c project with the layout, build, tests, formatting and lint
already set up, like `cargo new` but for c89 and make

    cinit hello          a program
    cinit --lib counter  a library

start names with a lowercase letter. use lowercase letters, digits and
underscores. programs can also use hyphens. library names become struct
tags, so C89 keywords are reserved.

## install

    make install         puts cinit in ~/.local/bin
    make test            generate and test a program and a library
    make test-compilers  run the suite with both gcc and clang

stage cinit or a generated library for packaging with
`make install PREFIX=/usr DESTDIR="$pkgdir"`. the staging directory is
only used for copying files. the installed prefix stays `/usr`.

## what you get

    hello/
        Makefile
        .clang-format
        .clang-tidy
        .gitignore
        README.md
        src/main.c
        tests/check.h
        tests/test_example.c

a library also gets `include/counter/counter.h` for its public header and a
`counter.pc.in` so other projects can find it with pkg-config

## make targets

    make                 debug build, address and undefined behavior sanitizers on
    make release         -O2 build
    make run             build and run (programs only)
    make test            build and run every tests/test_*.c
    make fmt             clang-format everything
    make check-fmt       fail if anything isn't formatted
    make lint            clang-tidy, bug finding checks only
    make check           build, check-fmt, lint and test
    make install         install the release build (libraries only)
    make clean           remove build/

output goes to `build/debug/` or `build/release/`

## tests

each `tests/test_*.c` is its own program with its own `main`. `tests/check.h`
gives you `CHECK(condition)`, which prints the file and line when it fails,
and `CHECKS_RESULT` to return from `main`. a program's tests link every object
except `main.o`, a library's tests link the static library

## needs

cinit uses a POSIX shell, git and standard command line tools.

generated projects use GNU make and its default C compiler, `cc`.
gcc and clang both work. use `make CC=clang` to choose one explicitly.
debug builds need the address and undefined behavior sanitizer runtimes.
libraries also use `ar`. formatting and linting use clang-format and clang-tidy.
the templates are tested with clang-format 19 and 20 and clang-tidy 19.

## license

0BSD, see LICENSE. projects cinit makes are yours, no credit needed
