#!/bin/sh
set -eu
if [ "$#" -ne 4 ]; then
    echo "usage: sh $0 UPSTREAM OUTPUT FIRST_SEED_ID SEED_COUNT" >&2
    exit 2
fi
upstream=$(cd "$1" && pwd -P)
project=$(cd "$(dirname "$0")/.." && pwd -P)
mkdir -p "$2"
output=$(cd "$2" && pwd -P)
revision=06567ccbad10580d78dd7863b15d23f41076d57f
git_root=${HQC_GIT_CHECKOUT:-$upstream}
test "$("${GIT:-git}" -C "$git_root" rev-parse HEAD)" = "$revision"
test -z "$("${GIT:-git}" -C "$git_root" status --porcelain)"
case "$output/" in "$upstream/"*) exit 2;; esac
cd "$upstream"
"${CC:-cc}" -O3 -std=c11 -Wall -Wextra -DREF_MODE -Isrc/common \
    -Isrc/common/hqc-1 -Isrc/ref -Isrc/ref/hqc-1 -Ilib/fips202 \
    "$project/sim/search_hqc51_support1.c" src/common/symmetric.c \
    src/ref/vector.c lib/fips202/fips202.c -Wl,--wrap=xof_get_bytes \
    -o "$output/search_hqc51_support1"
printf 'UPSTREAM_REVISION=%s\n' "$revision"
"$output/search_hqc51_support1" "$3" "$4"
