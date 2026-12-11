# KeyGen

本版 KeyGen 控制位于公用时序控制器内。 在 [KEM 时序控制器](../kem/hqc_kem_seq_fast.v) 中跟踪密钥生成，稀疏向量采样及公钥计算分别调用 [采样器](../shared/sampler/) 和 [多项式乘法器](../shared/multiplier/)。
