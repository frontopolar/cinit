# cinit

start a new C89 project with a `Makefile`, tests, sanitizers,
`clang-format` and `clang-tidy` already configured.

like `cargo new`, but for C.

    cinit hello               a program
    cinit --lib counter       a library
    cinit --systemd watcher   a foreground service

start names with a lowercase letter. use lowercase letters, digits and
underscores. programs can also use hyphens. library names become struct
tags, so C89 keywords are reserved.

## install

    make install         puts cinit in ~/.local/bin
    make test            generate and test a program and a library
    make test-compilers  run the suite with both gcc and clang

stage `cinit` or a generated library for packaging with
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

both templates include `.clang-format` and `.clang-tidy`. once the tools
are on your `PATH`, run `make fmt` to format your code or `make lint` to
check for bugs. `make check` builds the project, checks formatting,
runs the linter and runs the tests.

a library also gets `include/counter/counter.h` for its public header and a
`counter.pc.in` so other projects can find it with `pkg-config`.

## `make` targets

    make                 debug build, address and undefined behavior sanitizers on
    make release         -O2 build
    make run             build and run (programs only)
    make test            build and run every tests/test_*.c
    make fmt             format everything with clang-format
    make check-fmt       fail if anything isn't formatted
    make lint            run clang-tidy, bug finding checks only
    make check           build, check-fmt, lint and test
    make install         install the release build (libraries only)
    make clean           remove build/

output goes to `build/debug/` or `build/release/`.

## systemd services

`cinit --systemd watcher` adds `systemd/watcher.service` and two
`make` targets to the program template. the starter runs in the foreground
until it receives `SIGINT` or `SIGTERM`.

the service starts without waiting for the network by default. uncomment
both `Wants=` and `After=` in `systemd/watcher.service` to wait for
`network-online.target`. the generated `README.md` covers boot targets,
restart settings, writable storage and how to apply unit changes.

    cinit --systemd watcher
    cd watcher
    make release
    sudo make install-systemd
    systemctl status watcher.service
    journalctl -u watcher.service -f
    sudo make uninstall-systemd

the install target copies the release binary to `/usr/local/libexec/watcher`
and the unit to `/etc/systemd/system/watcher.service`, reloads systemd,
enables startup at boot and starts or restarts the service. after editing
the unit, rerun `sudo make install-systemd`. if the code changed, run
`make release` first. the uninstall target stops and disables
the service and removes only those two files.

each install runs `systemctl reenable` to refresh the unit's boot links.
put extra targets in `WantedBy=` because reinstalling can remove links
added by hand.

keep the first line of the unit file. the targets check this marker to
avoid changing unrelated services with the same name.

for staging, use `make install-systemd DESTDIR="$pkgdir"`. with `DESTDIR`
set, both targets skip `systemctl` and operate under the staging root.

## tests

each `tests/test_*.c` is its own program with its own `main`. `tests/check.h`
gives you `CHECK(condition)`, which prints the file and line when it fails,
and `CHECKS_RESULT` to return from `main`. a program's tests link every object
except `main.o`. a library's tests link the static library.

## requirements

**to run `cinit`**

- a POSIX shell and standard command line tools
- `git`

**to build generated projects**

- GNU `make`
- a C compiler (`gcc` or `clang`)
- address and undefined behavior sanitizer runtimes for debug builds
- `ar` for static libraries

`make` uses `cc` by default. use `make CC=clang` to choose a compiler explicitly.

**for formatting and linting**

- `clang-format` 19 or newer
- `clang-tidy`

you can generate and build projects without either tool. the templates
have been tested with `clang-format` 19 and 20 and `clang-tidy` 19.

## license

0BSD, see `LICENSE`. projects `cinit` makes are yours, no credit needed.
