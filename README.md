# cinit

start a new c project with the layout, build, tests, formatting and lint
already set up, like `cargo new` but for c89 and make

    cinit hello          a program
    cinit --lib counter  a library

## install

    make install         puts cinit in ~/.local/bin
    make test            makes a program and a library and runs all their targets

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
    make check           check-fmt, lint and test
    make install         install the release build (libraries only)
    make clean           remove build/

output goes to `build/debug/` or `build/release/`

## tests

each `tests/test_*.c` is its own program with its own `main`. `tests/check.h`
gives you `CHECK(condition)`, which prints the file and line when it fails,
and `CHECKS_RESULT` to return from `main`. a program's tests link every object
except `main.o`, a library's tests link the static library

## needs

gcc, gnu make, clang-format and clang-tidy

## license

0BSD, see LICENSE. projects cinit makes are yours, no credit needed
