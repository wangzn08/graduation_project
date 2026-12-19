/* 第33轮。将测试向量的 seed_kem、m、salt 依次送入 v5.1 C 参考实现。
 * 仅供仿真生成预期字节，严禁将这里的确定性 randombytes 链入生产代码。 */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "hqc-kem.h"
#include "parameters.h"
#include "randombytes.h"

_Static_assert(CRYPTO_SECRETKEYBYTES == SEED_BYTES, "expected compressed secret key");
_Static_assert(VEC_N_SIZE_BYTES + VEC_N1N2_SIZE_BYTES + SALT_BYTES ==
               CRYPTO_CIPHERTEXTBYTES, "ciphertext framing");
_Static_assert(PARAM_N % 8 && PARAM_N % 8 < 8, "expected unused high bits");
_Static_assert((LEVEL == 1 && PARAM_K == 16) || (LEVEL == 3 && PARAM_K == 24) ||
               (LEVEL == 5 && PARAM_K == 32), "wrong level");

static unsigned calls;

int randombytes(uint8_t *out, size_t n) {
    const size_t fields[] = {SEED_BYTES, PARAM_K, SALT_BYTES};
    if (calls >= 3 || n != fields[calls] || fread(out, 1, n, stdin) != n) return -1;
    ++calls;
    return 0;
}

int main(void) {
    uint8_t ek[CRYPTO_PUBLICKEYBYTES], dk[CRYPTO_SECRETKEYBYTES];
    uint8_t ct[CRYPTO_CIPHERTEXTBYTES], key[6][CRYPTO_BYTES];
    /* K、合法密文的解封装、四个独立无效密文的隐式拒绝输出。 */
    if (hqc_kem_keygen(ek, dk) || hqc_kem_encaps(key[0], ct, ek) ||
        calls != 3 || fgetc(stdin) != EOF || ferror(stdin)) return 1;
    if (hqc_kem_decaps(key[1], dk, ct) || memcmp(key[0], key[1], CRYPTO_BYTES)) return 2;
    const size_t index[] = {0, sizeof ct - SALT_BYTES - 1, sizeof ct - 1, VEC_N_SIZE_BYTES - 1};
    const uint8_t flip[] = {1, 128, 1, 128};
    for (unsigned i = 0; i < 4; ++i) {
        ct[index[i]] ^= flip[i];
        if (hqc_kem_decaps(key[i + 2], dk, ct)) return 3;
        ct[index[i]] ^= flip[i];
        if (!memcmp(key[0], key[i + 2], CRYPTO_BYTES)) return 4;
    }
    if (fwrite(ek, 1, sizeof ek, stdout) != sizeof ek ||
        fwrite(dk, 1, sizeof dk, stdout) != sizeof dk ||
        fwrite(ct, 1, sizeof ct, stdout) != sizeof ct ||
        fwrite(key, 1, sizeof key, stdout) != sizeof key || fflush(stdout)) return 5;
    return 0;
}
