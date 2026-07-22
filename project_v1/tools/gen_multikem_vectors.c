// Generate one coherent HQC-128 keygen/encaps/decaps vector set plus a
// deterministic FO-reject mutation. The C reference is the sole oracle.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "api.h"
#include "parameters.h"
#include "symmetric.h"
#include "hqc.h"
#include "parsing.h"

static const char *out_dir;

typedef struct {
    const char *name;
    int byte_offset;
    uint8_t mask;
} reject_mutation_t;

static reject_mutation_t reject_mutation(int case_id) {
    static const reject_mutation_t mutations[10] = {
        {"u_body",                 0,                                      0x01},
        {"v_body",                 VEC_N_SIZE_BYTES + VEC_N1N2_SIZE_BYTES / 2, 0x04},
        {"u_tail_valid_bit0",      VEC_N_SIZE_BYTES - 1,                    0x01},
        {"u_tail_unused_bit5",      VEC_N_SIZE_BYTES - 1,                    0x20},
        {"u_tail_unused_bit7",      VEC_N_SIZE_BYTES - 1,                    0x80},
        {"v_last_byte",             VEC_N_SIZE_BYTES + VEC_N1N2_SIZE_BYTES - 1, 0x01},
        {"u_before_uv_boundary",    VEC_N_SIZE_BYTES - 2,                    0x40},
        {"v_after_uv_boundary",     VEC_N_SIZE_BYTES,                        0x08},
        {"salt0_after_vs_boundary", VEC_N_SIZE_BYTES + VEC_N1N2_SIZE_BYTES, 0x10},
        {"salt15_last_byte",        CIPHERTEXT_BYTES - 1,                    0x80}
    };
    if (case_id < 0) {
        fprintf(stderr, "CASE_ID must be non-negative\n");
        exit(2);
    }
    return mutations[case_id % 10];
}

static void dump_reject_mutation(int case_id, reject_mutation_t mutation) {
    char path[1024];
    snprintf(path, sizeof path, "%s/reject_mutation.txt", out_dir);
    FILE *file = fopen(path, "w");
    if (file == NULL) { perror(path); exit(2); }
    fprintf(file, "CASE=%d\n", case_id);
    fprintf(file, "NAME=%s\n", mutation.name);
    fprintf(file, "BYTE_OFFSET=%d\n", mutation.byte_offset);
    fprintf(file, "MASK=0x%02x\n", mutation.mask);
    fclose(file);
}

static uint8_t pattern(int case_id, int index, uint8_t tag) {
    uint32_t x = (uint32_t)(case_id + 1) * 0x9e3779b9u;
    x ^= (uint32_t)(index + 17) * 0x45d9f3bu;
    x ^= (uint32_t)tag * 0x27d4eb2du;
    x ^= x >> 16;
    x *= 0x7feb352du;
    x ^= x >> 15;
    return (uint8_t)x;
}

static uint64_t pack_le(const uint8_t *bytes, int offset, int count) {
    uint64_t word = 0;
    for (int i = 0; i < count; ++i) word |= (uint64_t)bytes[offset + i] << (8 * i);
    return word;
}

static void dump_words(const char *name, const uint64_t *words, int count) {
    char path[1024];
    snprintf(path, sizeof path, "%s/%s.mem", out_dir, name);
    FILE *file = fopen(path, "w");
    if (file == NULL) { perror(path); exit(2); }
    for (int i = 0; i < count; ++i)
        fprintf(file, "%016llx\n", (unsigned long long)words[i]);
    fclose(file);
}

static void dump_bytes(const char *name, const uint8_t *bytes, int byte_count) {
    int words = (byte_count + 7) / 8;
    uint64_t *packed = calloc((size_t)words, sizeof(*packed));
    if (packed == NULL) exit(2);
    for (int i = 0; i < words; ++i) {
        int remaining = byte_count - 8 * i;
        packed[i] = pack_le(bytes, 8 * i, remaining >= 8 ? 8 : remaining);
    }
    dump_words(name, packed, words);
    free(packed);
}

int main(int argc, char **argv) {
    if (argc != 3) {
        fprintf(stderr, "usage: %s CASE_ID OUTPUT_DIR\n", argv[0]);
        return 2;
    }
    int case_id = atoi(argv[1]);
    out_dir = argv[2];

    uint8_t seed[SEED_BYTES];
    uint8_t message[PARAM_SECURITY_BYTES];
    uint8_t salt[SALT_BYTES];
    uint8_t sigma[PARAM_SECURITY_BYTES];
    for (int i = 0; i < SEED_BYTES; ++i) seed[i] = pattern(case_id, i, 0x11);
    for (int i = 0; i < PARAM_SECURITY_BYTES; ++i) {
        message[i] = pattern(case_id, i, 0x22);
        sigma[i] = pattern(case_id, i, 0x33);
    }
    for (int i = 0; i < SALT_BYTES; ++i) salt[i] = pattern(case_id, i, 0x44);

    uint8_t ek[PUBLIC_KEY_BYTES] = {0};
    uint8_t dk_pke[64] = {0};
    hqc_pke_keygen(ek, dk_pke, seed);
    uint8_t seed_dk[SEED_BYTES];
    memcpy(seed_dk, dk_pke, SEED_BYTES);

    dump_bytes("kgseed", seed, SEED_BYTES);
    dump_bytes("kgseedek", ek, SEED_BYTES);
    dump_bytes("kgseeddk", seed_dk, SEED_BYTES);
    dump_bytes("kgs", ek + SEED_BYTES, VEC_N_SIZE_BYTES);

    uint8_t hash_ek[SEED_BYTES];
    uint8_t k_theta[SHARED_SECRET_BYTES + SEED_BYTES];
    uint8_t theta[SEED_BYTES];
    hash_h(hash_ek, ek);
    hash_g(k_theta, hash_ek, message, salt);
    memcpy(theta, k_theta + SHARED_SECRET_BYTES, SEED_BYTES);

    uint8_t theta_stream[3 * 4 * PARAM_OMEGA_R];
    shake256_xof_ctx theta_xof_ctx = {0};
    xof_init(&theta_xof_ctx, theta, SEED_BYTES);
    xof_get_bytes(&theta_xof_ctx, theta_stream, sizeof theta_stream);
    dump_bytes("ekhashh", hash_ek, sizeof hash_ek);
    dump_bytes("ekhashg", k_theta, sizeof k_theta);
    dump_bytes("ektheta_xof", theta_stream, sizeof theta_stream);

    ciphertext_kem_t ciphertext = {0};
    hqc_pke_encrypt(&ciphertext.c_pke, ek, (uint64_t *)message, theta);
    memcpy(ciphertext.salt, salt, SALT_BYTES);

    dump_bytes("ekseed", ek, SEED_BYTES);
    dump_bytes("eks", ek + SEED_BYTES, VEC_N_SIZE_BYTES);
    dump_bytes("ekm", message, PARAM_SECURITY_BYTES);
    dump_bytes("eksalt", salt, SALT_BYTES);
    dump_words("eku", ciphertext.c_pke.u, VEC_N_SIZE_64);
    dump_words("ekv", ciphertext.c_pke.v, VEC_N1N2_SIZE_64);
    dump_bytes("ekK", k_theta, SHARED_SECRET_BYTES);

    uint8_t dk_kem[CRYPTO_SECRETKEYBYTES] = {0};
    memcpy(dk_kem, ek, PUBLIC_KEY_BYTES);
    memcpy(dk_kem + PUBLIC_KEY_BYTES, seed_dk, SEED_BYTES);
    memcpy(dk_kem + PUBLIC_KEY_BYTES + SEED_BYTES, sigma, PARAM_SECURITY_BYTES);

    uint8_t serialized[CIPHERTEXT_BYTES] = {0};
    uint8_t dec_key[SHARED_SECRET_BYTES] = {0};
    hqc_c_kem_to_string(serialized, &ciphertext);
    crypto_kem_dec(dec_key, serialized, dk_kem);
    if (memcmp(dec_key, k_theta, SHARED_SECRET_BYTES) != 0) {
        fprintf(stderr, "case %d valid decapsulation key mismatch\n", case_id);
        return 3;
    }

    dump_bytes("dseedek", ek, SEED_BYTES);
    dump_bytes("ds", ek + SEED_BYTES, VEC_N_SIZE_BYTES);
    dump_bytes("dseeddk", seed_dk, SEED_BYTES);
    dump_bytes("dsigma", sigma, PARAM_SECURITY_BYTES);
    dump_words("du", ciphertext.c_pke.u, VEC_N_SIZE_64);
    dump_words("dv", ciphertext.c_pke.v, VEC_N1N2_SIZE_64);
    dump_bytes("dsalt", salt, SALT_BYTES);
    dump_bytes("dct", serialized, CIPHERTEXT_BYTES);
    dump_bytes("dK", dec_key, SHARED_SECRET_BYTES);

    reject_mutation_t mutation = reject_mutation(case_id);
    serialized[mutation.byte_offset] ^= mutation.mask;
    ciphertext_kem_t rejected = {0};
    hqc_c_kem_from_string(&rejected.c_pke, rejected.salt, serialized);
    uint8_t reject_key[SHARED_SECRET_BYTES] = {0};
    crypto_kem_dec(reject_key, serialized, dk_kem);
    dump_words("rdu", rejected.c_pke.u, VEC_N_SIZE_64);
    dump_words("rdv", rejected.c_pke.v, VEC_N1N2_SIZE_64);
    dump_bytes("rdct", serialized, CIPHERTEXT_BYTES);
    dump_bytes("rdK", reject_key, SHARED_SECRET_BYTES);
    dump_reject_mutation(case_id, mutation);

    if (memcmp(dec_key, reject_key, SHARED_SECRET_BYTES) == 0) {
        fprintf(stderr, "case %d reject key unexpectedly equals valid key\n", case_id);
        return 4;
    }
    printf("FO_REJECT_MUTATION case=%d name=%s byte=%d mask=0x%02x\n",
           case_id, mutation.name, mutation.byte_offset, mutation.mask);
    printf("MULTIKEM CASE %d GENERATED validK=%02x%02x rejectK=%02x%02x\n",
           case_id, dec_key[0], dec_key[1], reject_key[0], reject_key[1]);
    return 0;
}
