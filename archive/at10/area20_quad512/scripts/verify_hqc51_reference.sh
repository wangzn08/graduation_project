#!/bin/sh
# Run the pinned upstream HQC-1 portable KAT drivers without modifying upstream.
set -eu

if [ "$#" -ne 2 ]; then
    echo "usage: sh $0 UPSTREAM_CHECKOUT OUTPUT_DIRECTORY" >&2
    exit 2
fi
upstream=$(cd "$1" && pwd -P)
project=$(cd "$(dirname "$0")/.." && pwd -P)
mkdir -p "$2"
output=$(cd "$2" && pwd -P)
revision=06567ccbad10580d78dd7863b15d23f41076d57f
git_root=${HQC_GIT_CHECKOUT:-$upstream}
upstream_git() { "${GIT:-git}" -C "$git_root" "$@"; }
if [ "$upstream" = "$project/c_ref/model_v51" ]; then
    test "$(cat "$project/c_ref/HQC51_REVISION")" = "$revision"
    (cd "$upstream" && sha256sum -c "$project/c_ref/hqc51_sha256.txt")
else
    test "$(upstream_git rev-parse HEAD)" = "$revision"
    test -z "$(upstream_git status --porcelain)"
fi
case "$output/" in "$upstream/"*) echo "Use an out-of-tree output directory" >&2; exit 2;; esac

cd "$upstream"
crypto=${OPENSSL_CRYPTO_LIB:--lcrypto}
inc=${OPENSSL_INCLUDE_DIR:-/usr/include}
build_driver() {
    driver=$1
    source=$2
    shift 2
    "${CC:-cc}" -std=c11 -O2 -DREF_MODE "$@" \
        -I"$inc" -Itests/kats -Isrc/common -Isrc/common/hqc-1 \
        -Isrc/ref -Isrc/ref/hqc-1 -Ilib/fips202 -Ilib/nist-rng \
        "$source" src/common/*.c src/ref/*.c \
        lib/fips202/fips202.c lib/nist-rng/rng.c "$crypto" -o "$output/$driver"
}

build_driver test_kat tests/kats/test_kat.c
build_driver test_intermediates_values tests/kats/test_intermediates_values.c -DVERBOSE
build_driver export_hqc51_vectors "$project/c_ref/generators/export_hqc51_vectors.c"
cd "$output"
./test_kat
./test_intermediates_values > intermediates_values

# Git on Windows may check out tracked text with CRLF. Read the
# pinned Git blobs directly for strict comparison with Linux output.
if [ "$upstream" = "$project/c_ref/model_v51" ]; then
    cp "$upstream/kats/ref/hqc-1/PQCkemKAT_32.rsp" expected_kat.rsp
    cp "$upstream/kats/ref/hqc-1/intermediates_values" expected_intermediates_values
else
    upstream_git show HEAD:kats/ref/hqc-1/PQCkemKAT_32.rsp > expected_kat.rsp
    upstream_git show HEAD:kats/ref/hqc-1/intermediates_values > expected_intermediates_values
fi
# Windows C runtimes can emit CRLF in text mode.
sed -i 's/$//' PQCkemKAT_32.rsp intermediates_values
cmp expected_kat.rsp PQCkemKAT_32.rsp
cmp expected_intermediates_values intermediates_values
count=$(grep -c '^count = ' PQCkemKAT_32.rsp)
test "$count" -eq 100
mkdir -p rtl_vectors
(cd rtl_vectors && ../export_hqc51_vectors ../expected_kat.rsp &&
    sha256sum case_*.mem cross_ct.mem cross_pair.mem fo_mutations.csv > vectors_sha256.txt)
mkdir -p support1_witness_vectors
(cd support1_witness_vectors && ../export_hqc51_vectors --deadline-witnesses ../rtl_vectors/cross_ct.mem &&
    sha256sum case_*.mem cross_ct.mem cross_pair.mem > vectors_sha256.txt)
{
    printf 'UPSTREAM_REVISION=%s\n' "$revision"
    printf 'KEM_KAT_CASES=%s\n' "$count"
    printf 'RTL_STIMULUS_CASES=%s\nFO_REJECTION_ORACLE_CASES=%s\n' "$count" "$count"
    printf 'SHARED_CIPHERTEXT_ORACLE_CASES=%s\n' "$count"
    printf 'SHARED_PUBLIC_KEY_ENCAPS_CASES=2\n'
    printf 'SUPPORT1_DEADLINE_WITNESS_CASES=2\n'
    sha256sum PQCkemKAT_32.rsp intermediates_values
    printf 'STATUS=PASS\n'
} | tee reference_gate.txt
