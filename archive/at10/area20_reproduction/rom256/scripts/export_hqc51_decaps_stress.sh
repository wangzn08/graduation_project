#!/bin/sh
# Build only the deterministic C oracle, with no NIST RNG/OpenSSL dependency.
set -eu
if [ "$#" -ne 2 ]; then
    echo "usage: sh $0 UPSTREAM_CHECKOUT OUTPUT_DIRECTORY" >&2
    exit 2
fi
upstream=$(cd "$1" && pwd -P)
project=$(cd "$(dirname "$0")/.." && pwd -P)
mkdir -p "$2"
output=$(cd "$2" && pwd -P)
case "$output/" in "$upstream/"*) exit 2;; esac
revision=06567ccbad10580d78dd7863b15d23f41076d57f
upstream_git() { "${GIT:-git}" -C "${HQC_GIT_CHECKOUT:-$upstream}" "$@"; }
if [ "$upstream" = "$project/c_ref/model_v51" ]; then
    test "$(cat "$project/c_ref/HQC51_REVISION")" = "$revision"
    (cd "$upstream" && sha256sum -c "$project/c_ref/hqc51_sha256.txt")
else
    test "$(upstream_git rev-parse HEAD)" = "$revision"
    test -z "$(upstream_git status --porcelain)"
fi
printf 'STATUS=RUNNING\n' > "$output/decoder_stress_gate.txt"
cd "$upstream"
"${CC:-cc}" -std=c11 -O2 -DREF_MODE -DHQC51_DECAPS_STRESS_ONLY \
    -ffunction-sections -Wl,--gc-sections \
    -Isrc/common -Isrc/common/hqc-1 -Isrc/ref -Isrc/ref/hqc-1 -Ilib/fips202 -Ilib/nist-rng \
    "$project/c_ref/generators/export_hqc51_vectors.c" src/common/*.c src/ref/*.c \
    lib/fips202/fips202.c -o "$output/export_stress"
cd "$output"
if [ "$upstream" = "$project/c_ref/model_v51" ]; then
    cp "$upstream/kats/ref/hqc-1/PQCkemKAT_32.rsp" expected_kat.rsp
else
    upstream_git show HEAD:kats/ref/hqc-1/PQCkemKAT_32.rsp > expected_kat.rsp
fi
./export_stress expected_kat.rsp
{
    printf 'UPSTREAM_REVISION=%s\nDECODER_STRESS_CASES=6\n' "$revision"
    sha256sum expected_kat.rsp case_*.mem
    printf 'STATUS=PASS\n'
} > decoder_stress_gate.txt
