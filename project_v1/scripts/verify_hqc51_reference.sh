#!/bin/sh
# Run the pinned upstream HQC-1 portable KAT drivers without modifying upstream.
set -eu

if [ "$#" -ne 2 ]; then
    echo "usage: sh $0 UPSTREAM_CHECKOUT OUTPUT_DIRECTORY" >&2
    exit 2
fi
upstream=$(cd "$1" && pwd -P)
mkdir -p "$2"
output=$(cd "$2" && pwd -P)
revision=06567ccbad10580d78dd7863b15d23f41076d57f
git_root=${HQC_GIT_CHECKOUT:-$upstream}
upstream_git() { "${GIT:-git}" -C "$git_root" "$@"; }
test "$(upstream_git rev-parse HEAD)" = "$revision"
test -z "$(upstream_git status --porcelain)"
case "$output/" in "$upstream/"*) echo "Use an out-of-tree output directory" >&2; exit 2;; esac

cd "$upstream"
crypto=${OPENSSL_CRYPTO_LIB:--lcrypto}
inc=${OPENSSL_INCLUDE_DIR:-/usr/include}
gold=$upstream/kats/ref/hqc-1

build_driver() {
    driver=$1
    shift
    "${CC:-cc}" -std=c11 -O2 -DREF_MODE "$@" \
        -I"$inc" -Itests/kats -Isrc/common -Isrc/common/hqc-1 \
        -Isrc/ref -Isrc/ref/hqc-1 -Ilib/fips202 -Ilib/nist-rng \
        "tests/kats/$driver.c" src/common/*.c src/ref/*.c \
        lib/fips202/fips202.c lib/nist-rng/rng.c "$crypto" -o "$output/$driver"
}

build_driver test_kat
build_driver test_intermediates_values -DVERBOSE
cd "$output"
./test_kat
./test_intermediates_values > intermediates_values

# Git on Windows may check out tracked text with CRLF. Read the
# pinned Git blobs directly for strict comparison with Linux output.
upstream_git show HEAD:kats/ref/hqc-1/PQCkemKAT_32.rsp > expected_kat.rsp
upstream_git show HEAD:kats/ref/hqc-1/intermediates_values > expected_intermediates_values
cmp expected_kat.rsp PQCkemKAT_32.rsp
cmp expected_intermediates_values intermediates_values
count=$(grep -c '^count = ' PQCkemKAT_32.rsp)
test "$count" -eq 100
{
    printf 'UPSTREAM_REVISION=%s\n' "$revision"
    printf 'KEM_KAT_CASES=%s\n' "$count"
    sha256sum PQCkemKAT_32.rsp intermediates_values
    printf 'STATUS=PASS\n'
} | tee reference_gate.txt
