#!/bin/sh
#
# makes a throwaway program and library with cinit and runs every make
# target on them, so a broken template shows up here instead of in a new project

set -e

root=$(pwd)
cinit=$root/cinit
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT

cd "$dir"

# Keep even an incorrectly staged install inside the temporary directory.
prefix="$dir/prefix"
stage="$dir/package root"
make -C "$root" install PREFIX="$prefix" DESTDIR="$stage"
test -x "$stage$prefix/bin/cinit"
make -C "$root" uninstall PREFIX="$prefix" DESTDIR="$stage"
test ! -e "$stage$prefix/bin/cinit"

"$cinit" hello
"$cinit" --lib counter

# Run check first so a previous build cannot hide a missing link step.
(cd hello && make check && test -x build/debug/hello && make && make release && make run)
(
    cd counter
    make check
    test -f build/debug/libcounter.a
    test -f build/debug/libcounter.so
    make
    make release
    make counter.pc PREFIX=/old VERSION=0.0.1
    DESTDIR="$stage" make install PREFIX="$prefix" VERSION=1.2.3
    test -f "$stage$prefix/include/counter/counter.h"
    test -f "$stage$prefix/lib/libcounter.a"
    test -f "$stage$prefix/lib/libcounter.so"
    pc="$stage$prefix/lib/pkgconfig/counter.pc"
    grep -Fxq "prefix=$prefix" "$pc"
    grep -Fxq "Version: 1.2.3" "$pc"
    test ! -e "$prefix"
    headers="$stage$prefix/include/counter"
    echo 'unrelated' > "$headers/other.h"
    DESTDIR="$stage" make uninstall PREFIX="$prefix"
    test ! -e "$stage$prefix/lib/libcounter.so"
    test ! -e "$headers/counter.h"
    grep -Fxq 'unrelated' "$headers/other.h"
    rm "$headers/other.h"
    DESTDIR="$stage" make uninstall PREFIX="$prefix"
    test ! -d "$headers"
)

# A test-only header must invalidate the executable that included it.
for project in hello counter
do
    (
        cd "$project"
        cp tests/check.h original.h
        printf '\n#undef CHECKS_RESULT\n#define CHECKS_RESULT 1\n' >> tests/check.h
        if make test > test.log 2>&1; then
            echo "stale tests after changing $project/tests/check.h" >&2
            exit 1
        fi
        grep -q '^FAIL ' test.log
        mv original.h tests/check.h
        touch tests/check.h
        make test
    )
done

# Deleting a source must also delete its symbols from every linked output.
for project in hello counter
do
    (
        cd "$project"
        case $project in
            hello)   set -- build/release/hello ;;
            counter) set -- build/release/libcounter.a build/release/libcounter.so ;;
        esac
        echo 'int cinit_retired;' > src/retired.c
        make release
        nm "$@" > symbols
        grep -q ' cinit_retired$' symbols
        rm src/retired.c
        make release
        nm "$@" > symbols
        if grep -q ' cinit_retired$' symbols; then
            echo "removed source still present in $project" >&2
            exit 1
        fi
    )
done

# Project names cannot collide with template parameters, guards or build paths.
for name in amount free check
do
    "$cinit" --lib "$name"
    (cd "$name" && make && make test)
done
"$cinit" tests
(cd tests && make && make test)

for name in int while bad-name 'two
lines'
do
    if "$cinit" --lib "$name" 2> invalid.log; then
        echo "accepted invalid library name $name" >&2
        exit 1
    fi
    test ! -e "$name"
done

# Service support is opt-in. Staging must never talk to the host manager.
test ! -e hello/systemd
test ! -e counter/systemd
if "$cinit" --lib --systemd invalid 2> invalid.log; then exit 1; fi
if "$cinit" --systemd --lib invalid 2> invalid.log; then exit 1; fi
test ! -e invalid
"$cinit" --systemd sky-watch
(
    cd sky-watch
    make check
    mkdir stub
    cat > stub/systemctl <<'EOF'
#!/bin/sh
touch systemctl-called
exit 1
EOF
    chmod +x stub/systemctl
    export PATH="$PWD/stub:$PATH"
    unit="$stage/etc/systemd/system/sky-watch.service"
    binary="$stage/usr/local/libexec/sky-watch"

    if make install-systemd DESTDIR="$stage" > install.log 2>&1; then exit 1; fi
    grep -q 'make release' install.log
    test ! -e "$unit"
    make release
    # Inspect the live recipe without touching the host. A plain enable
    # leaves stale target links when WantedBy changes between installs.
    make -n install-systemd DESTDIR= > install.plan
    grep -Fxq 'systemctl reenable sky-watch.service' install.plan
    make install-systemd DESTDIR="$stage"
    test -x "$binary"
    cmp build/release/sky-watch "$binary"
    cmp systemd/sky-watch.service "$unit"
    grep -Fxq 'ExecStart=/usr/local/libexec/sky-watch' "$unit"
    grep -Fxq 'WantedBy=multi-user.target' "$unit"
    grep -Fxq '#Wants=network-online.target' "$unit"
    grep -Fxq '#After=network-online.target' "$unit"
    if grep -Eq '^(Wants|After)=network-online[.]target' "$unit"; then exit 1; fi
    sed 's|^ExecStart=.*|& --foreground|' systemd/sky-watch.service > edited.service
    mv edited.service systemd/sky-watch.service
    DESTDIR="$stage" make install-systemd
    cmp systemd/sky-watch.service "$unit"
    make uninstall-systemd DESTDIR="$stage"
    test ! -e "$binary"
    test ! -e "$unit"

    echo 'unrelated' > "$unit"
    for target in install-systemd uninstall-systemd
    do
        if make "$target" DESTDIR="$stage" > conflict.log 2>&1; then exit 1; fi
        grep -Fxq 'unrelated' "$unit"
    done
    test ! -e systemctl-called
)

echo "all good"
