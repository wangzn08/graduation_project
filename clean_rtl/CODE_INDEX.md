# 代码索引

本文件说明本工程中每个源代码、testbench、向量生成器和仿真配置文件的职责。
`rtl/top/hqc_kem_top.sv` 是正式集成路径；`rtl/legacy/` 仅保留用于历史行为比对。

## RTL

| 文件 | 职责 |
| --- | --- |
| `rtl/top/hqc_kem_top.sv` | 统一 KEM 顶层，按 mode 执行 keygen、encaps、decaps，并共享主运算资源。 |
| `rtl/common/hqc_kem_pkg.sv` | 统一顶层使用的模式、状态和参数定义。 |
| `rtl/common/hqc_pkg.sv` | 多参数集通用参数查询函数。 |
| `rtl/core/gf256_mul.sv` | GF(2^8) 乘法。 |
| `rtl/core/gf256_inv.sv` | GF(2^8) 求逆。 |
| `rtl/core/hqc_funnel_shifter.sv` | 循环位向量移位和窗口对齐。 |
| `rtl/core/hqc_macc_stage.sv` | 稀疏乘法的一段乘加数据通路。 |
| `rtl/core/hqc_sparse_mul.sv` | 单通道稀疏向量乘法。 |
| `rtl/core/hqc_sparse_mul_p.sv` | 多通道稀疏向量乘法。 |
| `rtl/hash/keccak_f1600.sv` | Keccak-f[1600] 置换。 |
| `rtl/hash/hqc_sponge.sv` | 统一顶层使用的 Keccak 吸收和挤出控制器。 |
| `rtl/hash/sha3_core.sv` | SHA3/SHAKE 核心。 |
| `rtl/hash/hqc_sha3_hash.sv` | 固定长度 SHA3 哈希封装。 |
| `rtl/hash/hqc_xof.sv` | SHAKE XOF 封装，用于生成 HQC 向量。 |
| `rtl/sampler/hqc_sampler_idx.sv` | 统一顶层的索引采样器。 |
| `rtl/sampler/sampler_fixed_weight.sv` | 固定重量支持集生成。 |
| `rtl/sampler/hqc_sample2_core.sv` | sample2 的基础采样实现。 |
| `rtl/sampler/hqc_sample2.sv` | 从 seed 生成 keygen 所需的 x/y 支持集。 |
| `rtl/sampler/hqc_sample3_core.sv` | sample3 的基础采样实现。 |
| `rtl/sampler/hqc_sample3.sv` | 从 theta 生成 encaps 所需的 r2/e/r1 支持集。 |
| `rtl/codec/reed_solomon_encode.sv` | Reed-Solomon 编码。 |
| `rtl/codec/reed_solomon_decode.sv` | Reed-Solomon 解码和纠错。 |
| `rtl/codec/reed_muller_encode.sv` | Reed-Muller 编码。 |
| `rtl/codec/reed_muller_decode.sv` | Reed-Muller 解码。 |
| `rtl/codec/rs_codec.sv` | RS 编解码历史封装。 |
| `rtl/codec/rm_codec.sv` | RM 编解码历史封装。 |
| `rtl/codec/hqc_code_encode.sv` | HQC 级联码编码：RS 后接 RM。 |
| `rtl/codec/hqc_code_decode.sv` | HQC 级联码解码：RM 后接 RS。 |
| `rtl/codec/hqc_pke_keygen.sv` | PKE 密钥生成：计算 s = x + y*h。 |
| `rtl/codec/hqc_pke_encrypt.sv` | PKE 加密：生成 u 和 v。 |
| `rtl/codec/hqc_pke_decrypt.sv` | PKE 解密：从 u/v 恢复消息。 |
| `rtl/codec/hqc_fo_select.sv` | FO 变换的重加密比对和共享密钥选择。 |
| `rtl/mem/hqc_kem_mem.sv` | 统一顶层的多 bank 向量存储。 |
| `rtl/legacy/hqc_keygen.sv` | 历史独立 keygen wrapper。 |
| `rtl/legacy/hqc_encaps.sv` | 历史独立 encaps wrapper。 |
| `rtl/legacy/hqc_decaps.sv` | 历史独立 decaps wrapper。 |

## Testbench

所有 `tb/*.sv` 均从 `tb/vectors/*.mem` 读取 C 黄金向量并输出统一 PASS 标志。

| 文件 | 覆盖模块或流程 |
| --- | --- |
| `tb_hqc_kem.sv` | 正式统一顶层的 keygen、encaps、decaps 顺序回归。 |
| `tb_keygen.sv`、`tb_encaps.sv`、`tb_decaps.sv` | 历史三条独立 KEM wrapper。 |
| `tb_pke_keygen.sv`、`tb_pke_encrypt.sv`、`tb_pke_decrypt.sv` | PKE 三个阶段。 |
| `tb_code_encode.sv`、`tb_code_decode.sv` | HQC 级联码编码和解码。 |
| `tb_rs_encode.sv`、`tb_rs_decode.sv` | Reed-Solomon 编码和解码。 |
| `tb_rm_encode.sv`、`tb_rm_decode.sv` | Reed-Muller 编码和解码。 |
| `tb_sparse_mul.sv` | 单通道稀疏乘法。 |
| `tb_sparse_mul_p.sv` | 多通道稀疏乘法。 |
| `tb_macc.sv` | 稀疏乘法乘加级。 |
| `tb_keccak.sv`、`tb_sha3.sv`、`tb_sponge.sv`、`tb_xof.sv`、`tb_hash.sv` | Keccak、SHA3、sponge、XOF 和 HQC 哈希封装。 |
| `tb_sampler.sv`、`tb_sampler_idx.sv`、`tb_sample2.sv`、`tb_sample3.sv` | 固定重量采样及其上层 sample2/sample3。 |
| `tb_fo_select.sv` | FO 密钥选择。 |
| `tb_kem_mem.sv` | 统一向量存储接口与 bank 行为。 |

## C 黄金模型

`golden/hqc_c_ref/` 是算法参考代码；`ref` 是本工程生成向量时使用的标量实现，
`x86_64` 是同算法的优化实现。

| 文件 | 职责 |
| --- | --- |
| `lib/fips202/fips202.c`、`lib/fips202/fips202.h` | Keccak、SHA3、SHAKE 的 C 实现和接口。 |
| `src/common/kem.c` | NIST KEM API：keypair、encaps、decaps。 |
| `src/common/code.c`、`src/common/code.h` | HQC 级联码接口和编解码调度。 |
| `src/common/symmetric.c`、`src/common/symmetric.h` | XOF、hash_g/hash_h/hash_i/hash_j 和随机源封装。 |
| `src/common/fft.c`、`src/common/fft.h` | RS 解码所需的有限域 FFT。 |
| `src/common/crypto_memset.c`、`src/common/crypto_memset.h` | 安全内存清零。 |
| `src/common/reed_muller.h` | Reed-Muller 公共接口。 |
| `src/common/hqc-1/api.h`、`src/common/hqc-3/api.h`、`src/common/hqc-5/api.h` | 三个 HQC 参数集的 NIST API 尺寸定义。 |
| `src/ref/hqc.c`、`src/ref/hqc.h` | 标量 PKE keygen/encrypt/decrypt。 |
| `src/ref/vector.c`、`src/ref/vector.h` | 二进制向量、支持集和随机向量操作。 |
| `src/ref/gf2x.c`、`src/ref/gf2x.h` | GF(2)[X] 循环乘法。 |
| `src/ref/gf.c`、`src/ref/gf.h` | GF(2^8) 算术。 |
| `src/ref/reed_solomon.c` | 标量 Reed-Solomon 编解码。 |
| `src/ref/reed_muller.c` | 标量 Reed-Muller 编解码。 |
| `src/ref/parsing.c`、`src/ref/parsing.h` | 公钥、私钥、密文的序列化与解析。 |
| `src/ref/data_structures.h` | 标量实现的数据结构。 |
| `src/ref/hqc-1/parameters.h`、`src/ref/hqc-3/parameters.h`、`src/ref/hqc-5/parameters.h` | 三个参数集的算法参数。 |
| `src/ref/hqc-1/reed_solomon.h`、`src/ref/hqc-3/reed_solomon.h`、`src/ref/hqc-5/reed_solomon.h` | 参数集对应的 RS 常量与接口。 |
| `src/x86_64/common/hqc.c`、`src/x86_64/common/hqc.h` | x86_64 PKE 逻辑。 |
| `src/x86_64/common/vector.h`、`src/x86_64/common/gf2x.h` | x86_64 向量和多项式乘法接口。 |
| `src/x86_64/common/parsing.c`、`src/x86_64/common/parsing.h` | x86_64 密钥和密文解析。 |
| `src/x86_64/common/data_structures.h` | x86_64 数据结构。 |
| `src/x86_64/common/reed_solomon.h` | x86_64 RS 接口。 |
| `src/x86_64/common/hqc-1/gf2x.c`、`src/x86_64/common/hqc-3/gf2x.c`、`src/x86_64/common/hqc-5/gf2x.c` | 三个参数集的优化循环乘法。 |
| `src/x86_64/common/hqc-1/parameters.h`、`src/x86_64/common/hqc-3/parameters.h`、`src/x86_64/common/hqc-5/parameters.h` | x86_64 参数定义。 |
| `src/x86_64/avx256/gf.c`、`src/x86_64/avx256/gf.h` | AVX2 GF(2^8) 算术。 |
| `src/x86_64/avx256/vector.c` | AVX2 向量操作。 |
| `src/x86_64/avx256/reed_muller.c` | AVX2 Reed-Muller 编解码。 |
| `src/x86_64/avx256/hqc-1/reed_solomon.c`、`src/x86_64/avx256/hqc-3/reed_solomon.c`、`src/x86_64/avx256/hqc-5/reed_solomon.c` | 三个参数集的 AVX2 RS 编解码。 |

## 向量生成器

`tools/gen_vectors/generate_vectors.ps1` 编译并运行下列源文件。它们均调用 C 黄金模型，
并向 `tb/vectors/` 写入对应的 `.mem` 文件。

| 文件 | 生成内容 |
| --- | --- |
| `gen_keygen_vectors.c` | 统一 KEM keygen 的 seed、seed_ek、seed_dk、s。 |
| `gen_encaps_vectors.c` | encaps 的 ek、消息、salt、u、v、K。 |
| `gen_decaps_vectors.c` | decaps 的密钥材料、密文和 K。 |
| `gen_mul_vectors.c` | 稀疏乘法索引、输入和多字宽期望结果。 |
| `gen_pke_kg_enc_vectors.c` | PKE keygen 和 encrypt 向量，包含 `kgs_pke.mem`。 |
| `gen_pke_decrypt_vectors.c` | PKE decrypt 向量。 |
| `gen_code_vectors.c` | HQC 级联码编解码向量。 |
| `gen_rs_vectors.c`、`gen_rs_decode_vectors.c` | RS 编码和带错误解码向量。 |
| `gen_rm_vectors.c` | RM 编解码和注错向量。 |
| `gen_hash_vectors.c` | HQC hash_i/hash_h 向量。 |
| `gen_keccak_vectors.c` | Keccak-f 输入输出向量。 |
| `gen_sha3_vectors.c` | SHA3-256/SHA3-512 向量。 |
| `gen_xof_vectors.c` | XOF 随机向量。 |
| `gen_sampler_vectors.c` | 固定重量 sampler 向量。 |
| `gen_sample2_vectors.c`、`gen_sample3_vectors.c` | sample2 和 sample3 支持集向量。 |

## ModelSim 配置

| 文件 | 职责 |
| --- | --- |
| `sim/run_modelsim.ps1` | 设置 ModelSim 许可、编译 filelist、运行 testbench 并检查 PASS 标志。 |
| `sim/modelsim_filelist_rtl.f` | `sparse_mul` 的编译文件列表。 |
| `sim/modelsim_filelist_mulp.f` | `mulp` 的编译文件列表。 |
| `sim/modelsim_filelist_keccak.f`、`modelsim_filelist_sha3.f`、`modelsim_filelist_sponge.f`、`modelsim_filelist_xof.f`、`modelsim_filelist_hash.f` | 哈希模块对应 filelist。 |
| `sim/modelsim_filelist_sampler.f`、`modelsim_filelist_sampler_idx.f`、`modelsim_filelist_s2.f`、`modelsim_filelist_s3.f` | 采样模块对应 filelist。 |
| `sim/modelsim_filelist_rs.f`、`modelsim_filelist_rsd.f`、`modelsim_filelist_rme.f`、`modelsim_filelist_rmd.f`、`modelsim_filelist_ce.f`、`modelsim_filelist_cd.f` | 编码模块对应 filelist。 |
| `sim/modelsim_filelist_kg.f`、`modelsim_filelist_en.f`、`modelsim_filelist_pkd.f`、`modelsim_filelist_fo.f` | PKE 与 FO 对应 filelist。 |
| `sim/modelsim_filelist_keygen.f`、`modelsim_filelist_encaps.f`、`modelsim_filelist_decaps.f`、`modelsim_filelist_kem.f` | KEM wrapper 与统一顶层对应 filelist。 |
| `sim/modelsim_filelist_kem_mem.f` | 共享向量存储 testbench 的 filelist。 |
