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

echo "all good"
