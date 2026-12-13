# KeyGen

从 [seed expansion](seed_expansion/hqc51_seed_expand.v) 查看 KEM 种子派生。Decaps 从私钥种子重建时复用这段流程。 在 [KEM 时序控制器](../kem/hqc_kem_seq_fast.v) 中跟踪密钥生成，稀疏向量采样及公钥计算分别调用 [采样器](../shared/sampler/) 和 [多项式乘法器](../shared/multiplier/)。
