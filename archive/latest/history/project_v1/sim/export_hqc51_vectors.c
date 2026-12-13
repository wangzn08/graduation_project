/* Test-only HQC-1 vector exporter. Algorithm operations are upstream C calls. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "code.h"
#include "gf2x.h"
#include "hqc-kem.h"
#include "hqc.h"
#include "parameters.h"
#include "parsing.h"
#include "rng.h"
#include "reed_muller.h"
#include "reed_solomon.h"
#include "symmetric.h"
#include "vector.h"

static void check(int ok, const char *message) {
    if (!ok) { fprintf(stderr, "%s\n", message); exit(EXIT_FAILURE); }
}

static unsigned nibble(char c) {
    if (c >= '0' && c <= '9') return (unsigned)(c - '0');
    if (c >= 'A' && c <= 'F') return (unsigned)(c - 'A' + 10);
    if (c >= 'a' && c <= 'f') return (unsigned)(c - 'a' + 10);
    check(0, "Invalid KAT hex");
    return 0;
}

static void read_value(FILE *rsp, const char *prefix, uint8_t *x, size_t len) {
    char line[2 * CRYPTO_CIPHERTEXTBYTES + 32];
    const size_t off = strlen(prefix);
    check(fgets(line, sizeof line, rsp) != NULL, "Truncated KAT response");
    check(!strncmp(line, prefix, off) && strcspn(line, "\r\n") == off + 2 * len, "Invalid KAT field");
    for (size_t j = 0; j < len; ++j)
        x[j] = (uint8_t)((nibble(line[off + 2*j]) << 4) | nibble(line[off + 2*j + 1]));
}

/* One byte per address: serialized byte zero is the first .mem line. */
static void emit(FILE *f, const uint8_t *x, size_t len) {
    for (size_t i = 0; i < len; ++i)
        check(fprintf(f, "%02x\n", x[i]) == 3, "Vector write failed");
    check(fclose(f) == 0, "Vector close failed");
}

static void field(unsigned i, const char *name, const uint8_t *x, size_t len) {
    char path[80];
    snprintf(path, sizeof path, "case_%03u_%s.mem", i, name);
    FILE *f = fopen(path, "w");
    check(f != NULL, "Cannot create vector file");
    emit(f, x, len);
}

static void word_field(unsigned i, const char *name, const uint64_t *words, size_t len) {
    uint8_t bytes[VEC_N1N2_SIZE_BYTES];
    check(len <= sizeof bytes, "Invalid word vector length");
    for (size_t j = 0; j < len; ++j) bytes[j] = (uint8_t)(words[j/8] >> (8*(j%8)));
    field(i, name, bytes, len);
}

static void decode_fields(unsigned i, const uint8_t *ct, const uint8_t *dk_pke, const uint8_t *m,
                          const char *residual_name, const char *symbols_name) {
    uint64_t u[VEC_N_PKE_WORDS] = {0}, v[VEC_N1N2_PKE_WORDS] = {0};
    uint64_t y[VEC_N_SIZE_64] = {0}, residual[VEC_N_SIZE_64] = {0};
    uint64_t symbols[VEC_N1_SIZE_64] = {0};
    uint8_t salt[SALT_BYTES];
    hqc_c_kem_from_string(u, v, salt, ct);
    hqc_dk_pke_from_string(y, dk_pke);
    vect_mul(residual, y, u);
    vect_truncate(residual);
    vect_add(residual, v, residual, VEC_N1N2_SIZE_64);
    word_field(i, residual_name, residual, VEC_N1N2_SIZE_BYTES);
    reed_muller_decode(symbols, residual);
    word_field(i, symbols_name, symbols, VEC_N1_SIZE_BYTES);
    if (m != NULL) {
        uint64_t decoded[(PARAM_K + 7)/8] = {0};
        code_decode(decoded, residual);
        for (size_t j = 0; j < PARAM_K; ++j)
            check((uint8_t)(decoded[j/8] >> (8*(j%8))) == m[j], "Valid residual does not decode to m");
    }
}

static void flip_rs_symbol(unsigned i, unsigned e, uint64_t *symbols) {
    // Stride three visits distinct locations modulo 46.
    const unsigned pos = (i + 45 + 3*e) % PARAM_N1;
    const uint64_t delta = 1 + (17*i + 13*e) % 255;
    symbols[pos/8] ^= delta << (8*(pos%8));
}

static void rs_boundary_fields(unsigned i, const uint64_t *m) {
    uint64_t symbols[VEC_N1_SIZE_64] = {0}, em[VEC_N1N2_SIZE_64] = {0};
    reed_solomon_encode(symbols, m);
    for (unsigned e = 0; e <= PARAM_T; ++e) {
        flip_rs_symbol(i, e, symbols);
        if (e + 1 < PARAM_T) continue;
        reed_muller_encode(em, symbols);
        if (e + 1 == PARAM_T) {
            uint64_t decoded[(PARAM_K+7)/8] = {0};
            code_decode(decoded, em);
            check(!memcmp(decoded, m, PARAM_K), "Official decoder failed at correction bound");
        }
        word_field(i, e + 1 == PARAM_T ? "rs15_residual" : "rs16_residual", em, VEC_N1N2_SIZE_BYTES);
        word_field(i, e + 1 == PARAM_T ? "rs15_rm_symbols" : "rs16_rm_symbols", symbols, VEC_N1_SIZE_BYTES);
    }
}

/* Count the pinned portable SHAKE calls without duplicating acceptance rules.
 * This search bound is for test selection only, not a sampler contract. */
static unsigned support1_y_bytes(const uint8_t *seed_dk) {
    shake256_xof_ctx sampled = {0}, replay;
    uint32_t indices[PARAM_OMEGA];
    uint8_t candidate[3];
    xof_init(&sampled, seed_dk, SEED_BYTES);
    replay = sampled;
    vect_generate_random_support1(&sampled, indices, PARAM_OMEGA);
    for (unsigned used = 3; used <= 4096; used += 3) {
        xof_get_bytes(&replay, candidate, sizeof candidate);
        if (!memcmp(&sampled, &replay, sizeof sampled)) return used;
    }
    check(0, "Support1 diagnostic replay did not converge");
    return 0;
}

static int export_deadline_witnesses(const char *source_ct) {
    FILE *input=fopen(source_ct,"r");
    uint8_t ct[CRYPTO_CIPHERTEXTBYTES];
    check(input!=NULL,"Cannot read canonical shared ciphertext");
    for (unsigned j=0;j<sizeof ct;++j) {
        unsigned byte;
        check(fscanf(input,"%2x",&byte)==1 && byte<=255,"Malformed shared ciphertext");
        ct[j]=(uint8_t)byte;
    }
    check(fclose(input)==0,"Cannot close source ciphertext");
    FILE *shared=fopen("cross_ct.mem","w");
    FILE *pair=fopen("cross_pair.mem","w");
    check(shared && pair,"Cannot create deadline witness manifests");
    emit(shared,ct,sizeof ct);
    const uint8_t ids[]={0,1};
    emit(pair,ids,sizeof ids);
    const uint64_t seed_ids[]={19680,370035};
    for (unsigned i=0;i<2;++i) {
        uint8_t seed[SEED_BYTES]={0}, pke_seed[SEED_BYTES], sigma[PARAM_K];
        uint8_t pk[CRYPTO_PUBLICKEYBYTES], pke_dk[SECRET_KEY_BYTES_PKE], hash[SEED_BYTES];
        uint8_t salt[SALT_BYTES], key[CRYPTO_BYTES], fallback[CRYPTO_BYTES];
        uint64_t u[VEC_N_PKE_WORDS]={0}, v[VEC_N1N2_PKE_WORDS]={0};
        shake256_xof_ctx kem={0};
        for (unsigned j=0;j<8;++j) seed[j]=(uint8_t)(seed_ids[i]>>(8*j));
        xof_init_dom_sep(&kem,seed,sizeof seed,PARAM_K);
        xof_get_bytes(&kem,pke_seed,sizeof pke_seed);
        xof_get_bytes(&kem,sigma,sizeof sigma);
        hqc_pke_keygen(pk,pke_dk,pke_seed);
        hash_h(hash,pk);
        hqc_c_kem_from_string(u,v,salt,ct);
        hash_j(fallback,hash,sigma,u,v,salt);
        check(!hqc_kem_decaps(key,seed,ct) && !memcmp(key,fallback,sizeof key),
              "Deadline witness did not take the official FO fallback path");
        field(i,"dk",seed,sizeof seed);
        field(i,"seed_dk",pke_dk,sizeof pke_dk);
        field(i,"ek",pk,sizeof pk);
        field(i,"hash_ek",hash,sizeof hash);
        field(i,"cross_key",key,sizeof key);
        decode_fields(i,ct,pke_dk,NULL,"cross_residual","cross_rm_symbols");
    }
    return EXIT_SUCCESS;
}

#ifdef HQC51_DECAPS_STRESS_ONLY
int main(int argc, char **argv) {
    check(argc == 2, "usage: export_hqc51_decaps_stress OFFICIAL_RSP");
    FILE *rsp = fopen(argv[1], "r");
    check(rsp != NULL, "Cannot read official KAT response");
    char line[128];
    for (unsigned i=0; i<6; ++i) {
        do { check(fgets(line, sizeof line, rsp) != NULL, "Missing KAT count"); }
        while (line[0]=='#' || line[0]=='\n' || line[0]=='\r');
        unsigned count;
        check(sscanf(line,"count = %u",&count)==1 && count==i,"Unexpected KAT count");
        uint8_t seed[48], pk[CRYPTO_PUBLICKEYBYTES], dk[CRYPTO_SECRETKEYBYTES];
        uint8_t ct[CRYPTO_CIPHERTEXTBYTES], ss[CRYPTO_BYTES], result[CRYPTO_BYTES], fallback[CRYPTO_BYTES];
        uint8_t pke_seed[SEED_BYTES], sigma[PARAM_K], ek_hash[SEED_BYTES], salt[SALT_BYTES];
        uint8_t pke_pk[PUBLIC_KEY_BYTES_PKE], pke_dk[SECRET_KEY_BYTES_PKE];
        read_value(rsp,"seed = ",seed,sizeof seed);
        read_value(rsp,"pk = ",pk,sizeof pk);
        read_value(rsp,"sk = ",dk,sizeof dk);
        read_value(rsp,"ct = ",ct,sizeof ct);
        read_value(rsp,"ss = ",ss,sizeof ss);
        check(!hqc_kem_decaps(result,dk,ct) && !memcmp(result,ss,sizeof ss),"Original Decaps mismatch");
        shake256_xof_ctx xof={0};
        xof_init_dom_sep(&xof,dk,sizeof dk,PARAM_K);
        xof_get_bytes(&xof,pke_seed,sizeof pke_seed);
        xof_get_bytes(&xof,sigma,sizeof sigma);
        hqc_pke_keygen(pke_pk,pke_dk,pke_seed);
        check(!memcmp(pk,pke_pk,sizeof pk),"PKE public key reconstruction mismatch");
        hash_h(ek_hash,pk);

        // Zero U makes the decoder residual equal the chosen canonical V.
        memset(ct,0,VEC_N_SIZE_BYTES);
        uint8_t *v_bytes=ct+VEC_N_SIZE_BYTES;
        uint8_t message[PARAM_K];
        if (i==3 || i==4) {
            uint64_t m[(PARAM_K+7)/8]={0}, symbols[VEC_N1_SIZE_64]={0}, v[VEC_N1N2_SIZE_64]={0};
            for (unsigned j=0;j<sizeof message;++j) {
                message[j]=(uint8_t)(0xa6+13*j);
                m[j/8] |= (uint64_t)message[j] << (8*(j%8));
            }
            reed_solomon_encode(symbols,m);
            for (unsigned e=0;e<PARAM_T+(i==4);++e) flip_rs_symbol(i,e,symbols);
            reed_muller_encode(v,symbols);
            for (unsigned j=0;j<VEC_N1N2_SIZE_BYTES;++j) v_bytes[j]=(uint8_t)(v[j/8]>>(8*(j%8)));
            if (i==3) field(i,"stress_message",message,sizeof message);
        } else {
            for (unsigned j=0;j<VEC_N1N2_SIZE_BYTES;++j)
                v_bytes[j]=i==0 ? 0 : i==1 ? 255 : i==2 ? 0x55 : (uint8_t)(73*j+(j>>4));
        }
        uint64_t u[VEC_N_PKE_WORDS]={0}, v[VEC_N1N2_PKE_WORDS]={0};
        hqc_c_kem_from_string(u,v,salt,ct);
        hash_j(fallback,ek_hash,sigma,u,v,salt);
        check(!hqc_kem_decaps(result,dk,ct) && !memcmp(result,fallback,sizeof result),"Stress case did not reject");
        field(i,"dk",dk,sizeof dk);
        field(i,"ek",pk,sizeof pk);
        field(i,"seed_dk",pke_dk,sizeof pke_dk);
        field(i,"hash_ek",ek_hash,sizeof ek_hash);
        field(i,"stress_ct",ct,sizeof ct);
        field(i,"stress_key",result,sizeof result);
        decode_fields(i,ct,pke_dk,i==3 ? message : NULL,"stress_residual","stress_rm_symbols");
    }
    check(fclose(rsp)==0,"Cannot close KAT response");
    puts("PASS: 6 official C decoder stress ciphertexts");
    return EXIT_SUCCESS;
}
#else
int main(int argc, char **argv) {
    if (argc==3 && !strcmp(argv[1],"--deadline-witnesses"))
        return export_deadline_witnesses(argv[2]);
    check(argc == 2, "usage: export_hqc51_vectors OFFICIAL_RSP");
    FILE *rsp = fopen(argv[1], "r");
    FILE *fo = fopen("fo_mutations.csv", "w");
    check(rsp && fo, "Cannot open response or mutation manifest");
    fprintf(fo, "case,byte,mask\n");
    const size_t u_bytes = VEC_N_SIZE_BYTES, v_bytes = VEC_N1N2_SIZE_BYTES;
    const size_t positions[] = {0, u_bytes-1, u_bytes, u_bytes+v_bytes-1,
                                u_bytes+v_bytes, CRYPTO_CIPHERTEXTBYTES-1};
    const uint8_t masks[] = {1, 0x80, 2, 0x80, 1, 0x80};
    char line[128];
    uint8_t common_ct[CRYPTO_CIPHERTEXTBYTES], cross_pair[2] = {0, 0};
    unsigned min_y = 4096, max_y = 0;
    for (unsigned i = 0; i < 100; ++i) {
        do {
            check(fgets(line, sizeof line, rsp) != NULL, "Missing KAT count");
        } while (line[0] == '#' || line[0] == '\n' || line[0] == '\r');
        unsigned count;
        char extra;
        check(sscanf(line, "count = %u %c", &count, &extra) == 1 && count == i, "Unexpected KAT count");
        uint8_t seed[48], pk[CRYPTO_PUBLICKEYBYTES], dk[CRYPTO_SECRETKEYBYTES];
        uint8_t ct[CRYPTO_CIPHERTEXTBYTES], ss[CRYPTO_BYTES];
        read_value(rsp, "seed = ", seed, sizeof seed);
        read_value(rsp, "pk = ", pk, sizeof pk);
        read_value(rsp, "sk = ", dk, sizeof dk);
        read_value(rsp, "ct = ", ct, sizeof ct);
        read_value(rsp, "ss = ", ss, sizeof ss);
        if (i == 0) {
            memcpy(common_ct, ct, sizeof ct);
            // Mutate V and keep U's serialization canonical for the RTL residual check.
            common_ct[u_bytes] ^= 2;
            FILE *common = fopen("cross_ct.mem", "w");
            check(common != NULL, "Cannot create shared ciphertext");
            emit(common, common_ct, sizeof common_ct);
        }

        uint8_t generated_pk[sizeof pk], generated_dk[sizeof dk], generated_ct[sizeof ct], key[sizeof ss];
        randombytes_init(seed, NULL, 256);
        check(!hqc_kem_keygen(generated_pk, generated_dk), "KeyGen failed");
        check(!memcmp(pk, generated_pk, sizeof pk) && !memcmp(dk, generated_dk, sizeof dk), "KAT KeyGen mismatch");
        check(!hqc_kem_encaps(key, generated_ct, pk), "Encaps failed");
        check(!memcmp(ct, generated_ct, sizeof ct) && !memcmp(ss, key, sizeof ss), "KAT Encaps mismatch");
        check(!hqc_kem_decaps(key, dk, ct) && !memcmp(ss, key, sizeof ss), "KAT Decaps mismatch");

        uint8_t seed_kem[sizeof dk], m[PARAM_K], salt[SALT_BYTES];
        randombytes_init(seed, NULL, 256);
        check(!randombytes(seed_kem, sizeof seed_kem) && !randombytes(m, sizeof m) &&
              !randombytes(salt, sizeof salt), "KAT randomness replay failed");
        check(!memcmp(seed_kem, dk, sizeof dk) &&
              !memcmp(salt, ct + sizeof ct - sizeof salt, sizeof salt), "KAT randomness layout mismatch");
        field(i, "dk", dk, sizeof dk);
        field(i, "m", m, sizeof m);
        field(i, "salt", salt, sizeof salt);
        field(i, "ek", pk, sizeof pk);
        field(i, "ct", ct, sizeof ct);
        field(i, "key", ss, sizeof ss);
        uint64_t m_words[(PARAM_K + 7)/8] = {0}, em[VEC_N1N2_SIZE_64] = {0};
        for (size_t j = 0; j < sizeof m; ++j) m_words[j/8] |= (uint64_t)m[j] << (8*(j%8));
        code_encode(em, m_words);
        word_field(i, "em", em, VEC_N1N2_SIZE_BYTES);
        rs_boundary_fields(i, m_words);

        uint8_t hpk[SEED_BYTES], k_theta[CRYPTO_BYTES + SEED_BYTES];
        uint8_t support_stream[4 * (2*PARAM_OMEGA_R + PARAM_OMEGA_E)];
        shake256_xof_ctx encrypt_xof = {0};
        hash_h(hpk, pk);
        hash_g(k_theta, hpk, m, salt);
        check(!memcmp(k_theta, ss, sizeof ss), "KAT hash_g key mismatch");
        field(i, "hash_ek", hpk, sizeof hpk);
        field(i, "theta", k_theta + CRYPTO_BYTES, SEED_BYTES);
        xof_init(&encrypt_xof, k_theta + CRYPTO_BYTES, SEED_BYTES);
        xof_get_bytes(&encrypt_xof, support_stream, sizeof support_stream);
        field(i, "support_stream", support_stream, sizeof support_stream);
        xof_init(&encrypt_xof, k_theta + CRYPTO_BYTES, SEED_BYTES);
        uint32_t indices[PARAM_OMEGA_R];
        uint8_t index_bytes[2*PARAM_OMEGA_R];
        static const char *names[] = {"r2", "e", "r1"};
        static const unsigned weights[] = {PARAM_OMEGA_R, PARAM_OMEGA_E, PARAM_OMEGA_R};
        for (unsigned job = 0; job < 3; ++job) {
            vect_generate_random_support2(&encrypt_xof, indices, weights[job]);
            for (unsigned j = 0; j < weights[job]; ++j) {
                index_bytes[2*j] = (uint8_t)indices[j];
                index_bytes[2*j+1] = (uint8_t)(indices[j] >> 8);
            }
            field(i, names[job], index_bytes, 2*weights[job]);
        }
        if (i == 0) {
            // Same loaded public key; change only the encapsulation randomness.
            uint8_t twin_seed[sizeof seed], twin_m[PARAM_K], twin_salt[SALT_BYTES];
            memcpy(twin_seed, seed, sizeof twin_seed);
            twin_seed[0] ^= 1;
            randombytes_init(twin_seed, NULL, 256);
            check(!hqc_kem_encaps(key, generated_ct, pk), "Twin Encaps failed");
            randombytes_init(twin_seed, NULL, 256);
            check(!randombytes(twin_m, sizeof twin_m) && !randombytes(twin_salt, sizeof twin_salt),
                  "Twin Encaps randomness replay failed");
            check(memcmp(twin_m, m, sizeof twin_m) &&
                  !memcmp(twin_salt, generated_ct + sizeof generated_ct - sizeof twin_salt, sizeof twin_salt),
                  "Twin Encaps fixture did not vary message or reproduce salt");
            hash_g(k_theta, hpk, twin_m, twin_salt);
            check(!memcmp(k_theta, key, sizeof key), "Twin Encaps key mismatch");
            field(0, "twin_m", twin_m, sizeof twin_m);
            field(0, "twin_salt", twin_salt, sizeof twin_salt);
            field(0, "twin_hash_ek", hpk, sizeof hpk);
            field(0, "twin_theta", k_theta + CRYPTO_BYTES, SEED_BYTES);
            field(0, "twin_ct", generated_ct, sizeof generated_ct);
            field(0, "twin_key", key, sizeof key);
            xof_init(&encrypt_xof, k_theta + CRYPTO_BYTES, SEED_BYTES);
            xof_get_bytes(&encrypt_xof, support_stream, sizeof support_stream);
            field(0, "twin_support_stream", support_stream, sizeof support_stream);
            xof_init(&encrypt_xof, k_theta + CRYPTO_BYTES, SEED_BYTES);
            vect_generate_random_support2(&encrypt_xof, indices, PARAM_OMEGA_R);
            for (unsigned j = 0; j < PARAM_OMEGA_R; ++j) {
                index_bytes[2*j] = (uint8_t)indices[j];
                index_bytes[2*j+1] = (uint8_t)(indices[j] >> 8);
            }
            field(0, "twin_r2", index_bytes, sizeof index_bytes);
        }

        uint64_t u[VEC_N_PKE_WORDS] = {0}, v[VEC_N1N2_PKE_WORDS] = {0};
        uint8_t pke_seed[SEED_BYTES], sigma[PARAM_K], ek_hash[SEED_BYTES], k_bar[CRYPTO_BYTES];
        shake256_xof_ctx xof = {0};
        xof_init_dom_sep(&xof, dk, sizeof dk, PARAM_K);
        xof_get_bytes(&xof, pke_seed, sizeof pke_seed);
        xof_get_bytes(&xof, sigma, sizeof sigma);
        uint8_t pke_ek[PUBLIC_KEY_BYTES_PKE], pke_dk[SECRET_KEY_BYTES_PKE];
        hqc_pke_keygen(pke_ek, pke_dk, pke_seed);
        check(sizeof pke_ek == sizeof pk && !memcmp(pke_ek, pk, sizeof pk), "PKE public key reconstruction mismatch");
        decode_fields(i, ct, pke_dk, m, "residual", "rm_symbols");
        const unsigned mutation = i % (sizeof masks / sizeof masks[0]);
        ct[positions[mutation]] ^= masks[mutation];
        decode_fields(i, ct, pke_dk, NULL, "reject_residual", "reject_rm_symbols");
        hqc_c_kem_from_string(u, v, salt, ct);
        hash_h(ek_hash, pk);
        hash_j(k_bar, ek_hash, sigma, u, v, salt);
        check(!hqc_kem_decaps(key, dk, ct) && !memcmp(key, k_bar, sizeof key) &&
              memcmp(key, ss, sizeof key), "Mutation did not select official fallback key");
        field(i, "reject_ct", ct, sizeof ct);
        field(i, "reject_key", key, sizeof key);
        hqc_c_kem_from_string(u, v, salt, common_ct);
        hash_j(k_bar, ek_hash, sigma, u, v, salt);
        check(!hqc_kem_decaps(key, dk, common_ct) && !memcmp(key, k_bar, sizeof key),
              "Shared ciphertext did not select official fallback key");
        field(i, "cross_key", key, sizeof key);
        decode_fields(i, common_ct, pke_dk, NULL, "cross_residual", "cross_rm_symbols");
        const unsigned y_bytes = support1_y_bytes(pke_dk);
        if (y_bytes < min_y) { min_y = y_bytes; cross_pair[0] = (uint8_t)i; }
        if (y_bytes > max_y) { max_y = y_bytes; cross_pair[1] = (uint8_t)i; }
        field(i, "seed_pke", pke_seed, sizeof pke_seed);
        field(i, "sigma", sigma, sizeof sigma);
        uint8_t pke_seeds[2 * SEED_BYTES];
        hash_i(pke_seeds, pke_seed);
        check(!memcmp(pke_seeds + SEED_BYTES, pk, SEED_BYTES), "PKE seed_ek mismatch");
        field(i, "seed_dk", pke_seeds, SEED_BYTES);
        field(i, "seed_ek", pke_seeds + SEED_BYTES, SEED_BYTES);
        fprintf(fo, "%u,%zu,%02x\n", i, positions[mutation], masks[mutation]);
    }
    while (fgets(line, sizeof line, rsp))
        check(line[0] == '\r' || line[0] == '\n', "Unexpected trailing KAT records");
    check(!ferror(rsp) && fclose(rsp) == 0 && fclose(fo) == 0, "Vector IO failed");
    check(min_y < max_y, "No Support1 consumption contrast in KAT corpus");
    FILE *pair = fopen("cross_pair.mem", "w");
    check(pair != NULL, "Cannot create cross-secret pair");
    emit(pair, cross_pair, sizeof cross_pair);
    printf("Shared ciphertext pair: case %u uses %u y bytes; case %u uses %u y bytes\n",
           cross_pair[0], min_y, cross_pair[1], max_y);
    puts("PASS: 100 official HQC-1 KATs and 200 confirmed implicit-rejection cases");
    return 0;
}
#endif
