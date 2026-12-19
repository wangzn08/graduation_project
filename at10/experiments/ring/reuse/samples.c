/*
 * Test-only driver for samples.py. The Python harness supplies public test
 * inputs to randombytes in KeyGen, Encaps order. No production randomness.
 */
#include <stdio.h>
#include <string.h>
#include <stdint.h>

#include "hqc-kem.h"
#include "randombytes.h"
#include "parameters.h"
#include "symmetric.h"
#include "vector.h"

static uint8_t inputs[SEED_BYTES + PARAM_K + SALT_BYTES];
static size_t used;

int randombytes(uint8_t *out, size_t length) {
    if (length > sizeof(inputs) - used) return -1;
    memcpy(out, inputs + used, length);
    used += length;
    return 0;
}

static int run_case(void) {
    uint8_t ek[CRYPTO_PUBLICKEYBYTES], dk[CRYPTO_SECRETKEYBYTES];
    uint8_t key[CRYPTO_BYTES], ct[CRYPTO_CIPHERTEXTBYTES];
    const uint8_t *m = inputs + SEED_BYTES, *salt = m + PARAM_K;
    used = 0;
    if (hqc_kem_keygen(ek, dk) || hqc_kem_encaps(key, ct, ek) ||
        used != sizeof(inputs) || memcmp(dk, inputs, SEED_BYTES)) return 1;

    /* Replay the first two Support1 draws in hqc_pke_keygen, in order. */
    shake256_xof_ctx kem = {0}, keygen = {0}, encryption = {0};
    uint8_t pke[SEED_BYTES], seeds[2 * SEED_BYTES];
    uint32_t y[PARAM_OMEGA], x[PARAM_OMEGA];
    xof_init_dom_sep(&kem, dk, SEED_BYTES, PARAM_K);
    xof_get_bytes(&kem, pke, SEED_BYTES);
    hash_i(seeds, pke);
    if (memcmp(ek, seeds + SEED_BYTES, SEED_BYTES)) return 1;
    xof_init(&keygen, seeds, SEED_BYTES);
    vect_generate_random_support1(&keygen, y, PARAM_OMEGA);
    vect_generate_random_support1(&keygen, x, PARAM_OMEGA);

    /* Support2 order in hqc_pke_encrypt is r2, e, r1. */
    uint8_t hpk[SEED_BYTES], key_theta[CRYPTO_BYTES + SEED_BYTES];
    uint32_t r2[PARAM_OMEGA_R], e[PARAM_OMEGA_E], r1[PARAM_OMEGA_R];
    hash_h(hpk, ek);
    hash_g(key_theta, hpk, m, salt);
    if (memcmp(key, key_theta, CRYPTO_BYTES)) return 1;
    xof_init(&encryption, key_theta + CRYPTO_BYTES, SEED_BYTES);
    vect_generate_random_support2(&encryption, r2, PARAM_OMEGA_R);
    vect_generate_random_support2(&encryption, e, PARAM_OMEGA_E);
    vect_generate_random_support2(&encryption, r1, PARAM_OMEGA_R);

    fwrite(ek, sizeof(ek), 1, stdout);
    fwrite(ct, sizeof(ct), 1, stdout);
    fwrite(y, sizeof(y), 1, stdout);
    fwrite(x, sizeof(x), 1, stdout);
    fwrite(r2, sizeof(r2), 1, stdout);
    fwrite(r1, sizeof(r1), 1, stdout);
    return ferror(stdout);
}

int main(void) {
    printf("%d %d %d %zu %zu %zu\n", PARAM_N, PARAM_OMEGA, PARAM_OMEGA_R,
           sizeof(inputs), (size_t)CRYPTO_PUBLICKEYBYTES, (size_t)CRYPTO_CIPHERTEXTBYTES);
    size_t count;
    while ((count = fread(inputs, 1, sizeof(inputs), stdin)) == sizeof(inputs)) {
        if (run_case()) return 1;
    }
    return count != 0 || ferror(stdin) || fflush(stdout);
}
