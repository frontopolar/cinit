#!/bin/sh
#
# makes a throwaway program and library with cinit and runs every make
# target on them, so a broken template shows up here instead of in a new project

set -e

cinit=$(pwd)/cinit
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT

cd "$dir"

"$cinit" hello
"$cinit" --lib counter

(cd hello && make && make release && make run && make check)
(cd counter && make && make release && make check && make install PREFIX="$dir/usr")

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

echo "all good"
