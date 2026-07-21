// Deterministic module vectors produced directly by the pinned HQC-128 C oracle.
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "parameters.h"
#include "symmetric.h"
#include "vector.h"
#include "gf2x.h"
#include "code.h"
#include "reed_muller.h"
#include "reed_solomon.h"

// Keep the official static Keccak permutation in this translation unit so the
// permutation vectors exercise the exact vendored implementation.
#include "../golden/hqc_c_ref/lib/fips202/fips202.c"

#define PATH_CAP 1024
#define STREAM_CAP 4096

static const char *output_dir;

static void fail(const char *message) {
    fprintf(stderr, "%s\n", message);
    exit(2);
}

static FILE *open_output(const char *name) {
    char path[PATH_CAP];
    if (snprintf(path, sizeof path, "%s/%s", output_dir, name) >= (int)sizeof path) fail("output path too long");
    FILE *file = fopen(path, "wb");
    if (file == NULL) {
        fprintf(stderr, "%s: %s\n", path, strerror(errno));
        exit(2);
    }
    return file;
}

static uint64_t mix64(uint64_t value) {
    value ^= value >> 30;
    value *= UINT64_C(0xbf58476d1ce4e5b9);
    value ^= value >> 27;
    value *= UINT64_C(0x94d049bb133111eb);
    return value ^ (value >> 31);
}

static uint64_t deterministic_u64(int case_id, int item, uint64_t tag) {
    return mix64(((uint64_t)(uint32_t)case_id << 32) ^ (uint32_t)item ^ tag);
}

static void deterministic_bytes(uint8_t *bytes, size_t count, int case_id, uint64_t tag) {
    for (size_t offset = 0; offset < count; offset += 8) {
        uint64_t word = deterministic_u64(case_id, (int)(offset / 8), tag);
        size_t take = count - offset < 8 ? count - offset : 8;
        for (size_t i = 0; i < take; ++i) bytes[offset + i] = (uint8_t)(word >> (8 * i));
    }
}

static void dump_packed(const char *name, const uint8_t *bytes, size_t byte_count, size_t word_bytes) {
    FILE *file = open_output(name);
    size_t words = (byte_count + word_bytes - 1) / word_bytes;
    for (size_t word = 0; word < words; ++word) {
        for (size_t i = word_bytes; i-- > 0;) {
            size_t index = word * word_bytes + i;
            fprintf(file, "%02x", index < byte_count ? bytes[index] : 0);
        }
        fputc('\n', file);
    }
    fclose(file);
}

static void dump_u32(const char *name, const uint32_t *values, size_t count) {
    FILE *file = open_output(name);
    for (size_t i = 0; i < count; ++i) fprintf(file, "%08x\n", values[i]);
    fclose(file);
}

static void case_name(char *buffer, size_t size, int case_id, const char *suffix) {
    if (snprintf(buffer, size, "case_%03d_%s.mem", case_id, suffix) >= (int)size) fail("case name too long");
}

static int generate_keccak(int cases) {
    FILE *manifest = open_output("manifest.txt");
    fprintf(manifest, "MODE=keccak\nCASES=%d\nLANES_PER_CASE=25\n", cases);
    for (int case_id = 0; case_id < cases; ++case_id) {
        uint64_t state[25] = {0};
        if (case_id == 0) {
            for (int lane = 0; lane < 25; ++lane) state[lane] = UINT64_C(0x0123456789abcdef) ^ (uint64_t)lane;
        } else if (case_id == 2) {
            state[0] = 1;
        } else if (case_id >= 3) {
            for (int lane = 0; lane < 25; ++lane) state[lane] = deterministic_u64(case_id - 3, lane, UINT64_C(0x4b454343414b));
        }
        uint64_t expected[25];
        memcpy(expected, state, sizeof state);
        KeccakF1600_StatePermute(expected);
        char input_name[64], expected_name[64];
        case_name(input_name, sizeof input_name, case_id, "input");
        case_name(expected_name, sizeof expected_name, case_id, "expected");
        dump_packed(input_name, (const uint8_t *)state, sizeof state, 8);
        dump_packed(expected_name, (const uint8_t *)expected, sizeof expected, 8);
        fprintf(manifest, "CASE=%03d INPUT=%s EXPECTED=%s RANDOM_STREAM_WORDS=NA\n", case_id, input_name, expected_name);
    }
    fclose(manifest);
    return 0;
}

static size_t sponge_length(int case_id, int domain, size_t rate) {
    static const int boundary_kind[9] = {0, 1, 7, 8, -1, -2, -3, -4, 4433};
    if (case_id < 27 && domain == case_id / 9) {
        int kind = boundary_kind[case_id % 9];
        if (kind >= 0) return (size_t)kind;
        if (kind == -1) return rate - 1;
        if (kind == -2) return rate;
        if (kind == -3) return rate + 1;
        return 2 * rate;
    }
    return (size_t)(deterministic_u64(case_id, domain, UINT64_C(0x53504f4e4745)) % 513);
}

static int generate_sponge(int cases) {
    FILE *manifest = open_output("manifest.txt");
    fprintf(manifest, "MODE=sponge\nCASES=%d\nDOMAINS=SHA3-256,SHA3-512,SHAKE256\n", cases);
    for (int case_id = 0; case_id < cases; ++case_id) {
        int domain = case_id < 27 ? case_id / 9 : case_id % 3;
        size_t rate = domain == 1 ? SHA3_512_RATE : SHAKE256_RATE;
        size_t input_len = sponge_length(case_id, domain, rate);
        size_t output_len = domain == 0 ? 32 : (domain == 1 ? 64 : (size_t)(1 + (case_id * 37) % 272));
        uint8_t *input = calloc(input_len == 0 ? 1 : input_len, 1);
        uint8_t *expected = calloc(output_len, 1);
        if (input == NULL || expected == NULL) fail("sponge allocation failed");
        deterministic_bytes(input, input_len, case_id, UINT64_C(0x53504f4e4745494e));
        if (domain == 0) sha3_256(expected, input, input_len);
        else if (domain == 1) sha3_512(expected, input, input_len);
        else shake256(expected, output_len, input, input_len);
        char input_name[64], expected_name[64];
        case_name(input_name, sizeof input_name, case_id, "message");
        case_name(expected_name, sizeof expected_name, case_id, "expected");
        dump_packed(input_name, input, input_len, 8);
        dump_packed(expected_name, expected, output_len, 8);
        const char *domain_name = domain == 0 ? "SHA3-256" : (domain == 1 ? "SHA3-512" : "SHAKE256");
        fprintf(manifest,
                "CASE=%03d DOMAIN=%s MSG_BYTES=%zu OUTPUT_BYTES=%zu INPUT=%s EXPECTED=%s RANDOM_STREAM_WORDS=NA\n",
                case_id, domain_name, input_len, output_len, input_name, expected_name);
        free(input);
        free(expected);
    }
    fclose(manifest);
    return 0;
}

static size_t derive_support1(const uint8_t *stream, size_t stream_size, uint32_t *support, uint16_t weight) {
    size_t offset = 0;
    uint16_t accepted = 0;
    while (accepted < weight) {
        if (offset + 3 > stream_size) fail("support1 random stream exhausted");
        uint32_t candidate = stream[offset] | ((uint32_t)stream[offset + 1] << 8) | ((uint32_t)stream[offset + 2] << 16);
        offset += 3;
        if (candidate >= UTILS_REJECTION_THRESHOLD) continue;
        candidate %= PARAM_N;
        int unique = 1;
        for (uint16_t i = 0; i < accepted; ++i) unique &= support[i] != candidate;
        if (unique) support[accepted++] = candidate;
    }
    return offset;
}

static size_t derive_support2(const uint8_t *stream, uint32_t *support, uint16_t weight) {
    for (uint32_t i = 0; i < weight; ++i) {
        const uint8_t *p = stream + 4 * i;
        uint32_t value = p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
        support[i] = i + (uint32_t)(((uint64_t)value * (PARAM_N - i)) >> 32);
    }
    for (int32_t i = weight - 2; i >= 0; --i) {
        for (uint32_t j = (uint32_t)i + 1; j < weight; ++j) {
            if (support[i] == support[j]) { support[i] = (uint32_t)i; break; }
        }
    }
    return 4u * weight;
}

static int generate_sampler(int cases) {
    static const char *variant_name[3] = {"support1_w66", "support1_w75", "support2_w75"};
    static const uint16_t weights[3] = {PARAM_OMEGA, PARAM_OMEGA_R, PARAM_OMEGA_R};
    FILE *manifest = open_output("manifest.txt");
    fprintf(manifest, "MODE=sampler\nCASES=%d\nVARIANTS_PER_CASE=3\n", cases);
    for (int case_id = 0; case_id < cases; ++case_id) {
        uint8_t seed[SEED_BYTES];
        deterministic_bytes(seed, sizeof seed, case_id, UINT64_C(0x53414d504c4552));
        for (int variant = 0; variant < 3; ++variant) {
            shake256_xof_ctx raw_ctx, official_ctx;
            uint8_t stream[STREAM_CAP];
            uint32_t derived[PARAM_OMEGA_R] = {0};
            uint32_t official[PARAM_OMEGA_R] = {0};
            xof_init(&raw_ctx, seed, sizeof seed);
            xof_get_bytes(&raw_ctx, stream, sizeof stream);
            size_t consumed = variant < 2 ? derive_support1(stream, sizeof stream, derived, weights[variant])
                                          : derive_support2(stream, derived, weights[variant]);
            xof_init(&official_ctx, seed, sizeof seed);
            if (variant < 2) vect_generate_random_support1(&official_ctx, official, weights[variant]);
            else vect_generate_random_support2(&official_ctx, official, weights[variant]);
            if (memcmp(derived, official, weights[variant] * sizeof(uint32_t)) != 0) fail("sampler derivation disagrees with official C");

            char seed_name[80], stream_name[80], expected_name[80];
            snprintf(seed_name, sizeof seed_name, "case_%03d_%s_seed.mem", case_id, variant_name[variant]);
            snprintf(stream_name, sizeof stream_name, "case_%03d_%s_random.mem", case_id, variant_name[variant]);
            snprintf(expected_name, sizeof expected_name, "case_%03d_%s_expected.mem", case_id, variant_name[variant]);
            dump_packed(seed_name, seed, sizeof seed, 8);
            dump_packed(stream_name, stream, consumed, 8);
            dump_u32(expected_name, official, weights[variant]);
            fprintf(manifest,
                    "CASE=%03d VARIANT=%s WEIGHT=%u INPUTS=%s,%s EXPECTED=%s RANDOM_STREAM_WORDS=%zu RANDOM_STREAM_BYTES=%zu\n",
                    case_id, variant_name[variant], weights[variant], seed_name, stream_name, expected_name,
                    (consumed + 7) / 8, consumed);
        }
    }
    fclose(manifest);
    return 0;
}

static void fill_support(uint32_t *support, uint16_t weight, int case_id) {
    static const uint32_t edge[5] = {0, 1, 127, 128, PARAM_N - 1};
    uint16_t used = 0;
    uint32_t attempt = 0;
    if (case_id < 5) support[used++] = edge[case_id];
    while (used < weight) {
        uint32_t candidate = (uint32_t)(deterministic_u64(case_id, (int)attempt++, UINT64_C(0x535041525345)) % PARAM_N);
        int unique = 1;
        for (uint16_t i = 0; i < used; ++i) unique &= support[i] != candidate;
        if (unique) support[used++] = candidate;
    }
}

static int generate_sparse_mul(int cases) {
    FILE *manifest = open_output("manifest.txt");
    fprintf(manifest, "MODE=sparse_mul\nCASES=%d\nN=%d\nPACKED_WORD_BITS=128\n", cases, PARAM_N);
    for (int case_id = 0; case_id < cases; ++case_id) {
        uint16_t weight = case_id < 5 ? 1 : (case_id % 2 ? PARAM_OMEGA : PARAM_OMEGA_R);
        uint32_t support[PARAM_OMEGA_R] = {0};
        uint64_t sparse[VEC_N_SIZE_64] = {0};
        uint64_t dense[VEC_N_SIZE_64] = {0};
        uint64_t product[VEC_N_SIZE_64] = {0};
        fill_support(support, weight, case_id);
        vect_write_support_to_vector(sparse, support, weight);
        if (case_id == 1) dense[0] = 1;
        else if (case_id == 2) {
            for (size_t i = 0; i < VEC_N_SIZE_64; ++i) dense[i] = UINT64_MAX;
        } else if (case_id == 3) {
            for (size_t i = 0; i < VEC_N_SIZE_64; ++i) dense[i] = UINT64_C(0xaaaaaaaaaaaaaaaa);
        } else if (case_id == 4) {
            for (size_t i = 0; i < VEC_N_SIZE_64; ++i) dense[i] = UINT64_C(0x5555555555555555);
        } else if (case_id >= 5) {
            for (size_t i = 0; i < VEC_N_SIZE_64; ++i) dense[i] = deterministic_u64(case_id, (int)i, UINT64_C(0x44454e5345));
        }
        dense[VEC_N_SIZE_64 - 1] &= BITMASK(PARAM_N, 64);
        vect_mul(product, sparse, dense);
        char indices_name[64], dense_name[64], expected_name[64];
        case_name(indices_name, sizeof indices_name, case_id, "indices");
        case_name(dense_name, sizeof dense_name, case_id, "dense");
        case_name(expected_name, sizeof expected_name, case_id, "expected");
        dump_u32(indices_name, support, weight);
        dump_packed(dense_name, (const uint8_t *)dense, VEC_N_SIZE_BYTES, 16);
        dump_packed(expected_name, (const uint8_t *)product, VEC_N_SIZE_BYTES, 16);
        fprintf(manifest,
                "CASE=%03d WEIGHT=%u INPUTS=%s,%s EXPECTED=%s RANDOM_STREAM_WORDS=NA\n",
                case_id, weight, indices_name, dense_name, expected_name);
    }
    fclose(manifest);
    return 0;
}

static void mutate_rs(uint8_t *received, int errors, int case_id) {
    for (int i = 0; i < errors; ++i) {
        int position = (case_id * 11 + i * 17) % PARAM_N1;
        received[position] ^= (uint8_t)(1 + ((case_id + i * 29) % 255));
    }
}

static int generate_codec(int cases) {
    FILE *manifest = open_output("manifest.txt");
    fprintf(manifest, "MODE=codec\nCASES=%d\nRM_EXHAUSTIVE_SYMBOLS=256\n", cases);

    FILE *rm_table = open_output("rm_all_symbols_expected.mem");
    for (int symbol = 0; symbol < 256; ++symbol) {
        uint64_t rs[VEC_N1_SIZE_64] = {0};
        uint64_t encoded[VEC_N1N2_SIZE_64] = {0};
        ((uint8_t *)rs)[0] = (uint8_t)symbol;
        reed_muller_encode(encoded, rs);
        const uint8_t *bytes = (const uint8_t *)encoded;
        for (int word = 0; word < 3; ++word) {
            for (int i = 16; i-- > 0;) fprintf(rm_table, "%02x", bytes[word * 16 + i]);
            fputc('\n', rm_table);
        }
    }
    fclose(rm_table);
    fprintf(manifest, "TABLE=rm_all_symbols_expected.mem INPUT=SYMBOL_00_TO_FF EXPECTED=THREE_128BIT_WORDS_PER_SYMBOL RANDOM_STREAM_WORDS=NA\n");

    for (int case_id = 0; case_id < cases; ++case_id) {
        uint64_t message[VEC_K_SIZE_BYTES / 8] = {0};
        uint64_t rs[VEC_N1_SIZE_64] = {0};
        uint64_t rs_received[VEC_N1_SIZE_64] = {0};
        uint64_t rs_decoded[VEC_K_SIZE_BYTES / 8] = {0};
        uint64_t encoded[VEC_N1N2_SIZE_64] = {0};
        uint64_t received[VEC_N1N2_SIZE_64] = {0};
        uint64_t decoded[VEC_K_SIZE_BYTES / 8] = {0};
        uint64_t rm_message[VEC_N1_SIZE_64] = {0};
        uint64_t rm_received[VEC_N1N2_SIZE_64] = {0};
        uint64_t rm_decoded[VEC_N1_SIZE_64] = {0};
        deterministic_bytes((uint8_t *)message, VEC_K_SIZE_BYTES, case_id, UINT64_C(0x434f444543));
        reed_solomon_encode(rs, message);
        code_encode(encoded, message);
        memcpy(rs_received, rs, sizeof rs);
        int errors = case_id % 17;
        mutate_rs((uint8_t *)rs_received, errors, case_id);
        reed_solomon_decode(rs_decoded, rs_received);
        reed_muller_encode(received, rs_received);
        code_decode(decoded, received);

        uint8_t rm_symbol = (uint8_t)deterministic_u64(case_id, 0, UINT64_C(0x524d53594d424f4c));
        ((uint8_t *)rm_message)[0] = rm_symbol;
        reed_muller_encode(rm_received, rm_message);
        int rm_errors = case_id % 65;
        for (int i = 0; i < rm_errors; ++i) {
            int bit = (case_id * 19 + i * 73) % 384;
            rm_received[bit / 64] ^= UINT64_C(1) << (bit % 64);
        }
        reed_muller_decode(rm_decoded, rm_received);

        char message_name[64], rs_name[64], rs_received_name[64], encoded_name[64], received_name[64];
        char rs_decoded_name[64], decoded_name[64], rm_symbol_name[64], rm_received_name[64], rm_decoded_name[64];
        case_name(message_name, sizeof message_name, case_id, "message");
        case_name(rs_name, sizeof rs_name, case_id, "rs_expected");
        case_name(rs_received_name, sizeof rs_received_name, case_id, "rs_received");
        case_name(encoded_name, sizeof encoded_name, case_id, "codec_expected");
        case_name(received_name, sizeof received_name, case_id, "codec_received");
        case_name(rs_decoded_name, sizeof rs_decoded_name, case_id, "rs_decoded_expected");
        case_name(decoded_name, sizeof decoded_name, case_id, "codec_decoded_expected");
        case_name(rm_symbol_name, sizeof rm_symbol_name, case_id, "rm_symbol");
        case_name(rm_received_name, sizeof rm_received_name, case_id, "rm_received");
        case_name(rm_decoded_name, sizeof rm_decoded_name, case_id, "rm_decoded_expected");
        dump_packed(message_name, (const uint8_t *)message, VEC_K_SIZE_BYTES, 16);
        dump_packed(rs_name, (const uint8_t *)rs, VEC_N1_SIZE_BYTES, 16);
        dump_packed(rs_received_name, (const uint8_t *)rs_received, VEC_N1_SIZE_BYTES, 16);
        dump_packed(encoded_name, (const uint8_t *)encoded, VEC_N1N2_SIZE_BYTES, 16);
        dump_packed(received_name, (const uint8_t *)received, VEC_N1N2_SIZE_BYTES, 16);
        dump_packed(rs_decoded_name, (const uint8_t *)rs_decoded, VEC_K_SIZE_BYTES, 16);
        dump_packed(decoded_name, (const uint8_t *)decoded, VEC_K_SIZE_BYTES, 16);
        dump_packed(rm_symbol_name, &rm_symbol, 1, 8);
        dump_packed(rm_received_name, (const uint8_t *)rm_received, 48, 16);
        dump_packed(rm_decoded_name, (const uint8_t *)rm_decoded, 1, 8);
        int correctable_match = memcmp(message, rs_decoded, VEC_K_SIZE_BYTES) == 0;
        fprintf(manifest,
                "CASE=%03d RS_ERRORS=%d RM_ERRORS=%d INPUTS=%s,%s,%s,%s,%s EXPECTED=%s,%s,%s,%s,%s CORRECTABLE_MATCH=%s RANDOM_STREAM_WORDS=NA\n",
                case_id, errors, rm_errors, message_name, rs_received_name, received_name, rm_symbol_name,
                rm_received_name, rs_name, encoded_name, rs_decoded_name, decoded_name, rm_decoded_name,
                correctable_match ? "YES" : "NO");
    }
    fclose(manifest);
    return 0;
}

int main(int argc, char **argv) {
    if (argc != 4) {
        fprintf(stderr, "usage: %s MODE OUTPUT_DIR CASES\n", argv[0]);
        return 2;
    }
    output_dir = argv[2];
    char *end = NULL;
    long parsed = strtol(argv[3], &end, 10);
    if (*argv[3] == '\0' || *end != '\0' || parsed < 1 || parsed > 10000) fail("invalid case count");
    int cases = (int)parsed;
    if (strcmp(argv[1], "keccak") == 0) return generate_keccak(cases);
    if (strcmp(argv[1], "sponge") == 0) return generate_sponge(cases);
    if (strcmp(argv[1], "sampler") == 0) return generate_sampler(cases);
    if (strcmp(argv[1], "sparse_mul") == 0) return generate_sparse_mul(cases);
    if (strcmp(argv[1], "codec") == 0) return generate_codec(cases);
    fprintf(stderr, "unknown mode: %s\n", argv[1]);
    return 2;
}
