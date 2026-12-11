# HQC v5.1 C 参考模型

`model_v51/` 来自官方提交 `06567ccbad10580d78dd7863b15d23f41076d57f`。`hqc51_sha256.txt` 保存源文件校验值，`../tb/vectors_v51/` 保存已生成的 100 组 KAT 仿真向量。

完整重跑需要 POSIX shell、C 编译器和 OpenSSL 开发库。从 `latest/` 运行：

```sh
sh scripts/verify_hqc51_reference.sh c_ref/model_v51 build/v51
python scripts/simulate.py --vectors build/v51/rtl_vectors --cases 100
```

独立的 C 译码压力向量导出只依赖 C 编译器：

```sh
sh scripts/export_hqc51_decaps_stress.sh c_ref/model_v51 build/decoder_stress
python scripts/simulate.py --operation decaps --decoder-stress --cases 6 --vectors build/decoder_stress
```

