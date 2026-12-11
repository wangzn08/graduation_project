# HQC-128 C 参考模型

`model/` 和 `generators/gen_multikem_vectors.c` 随该次迭代归档，来源见 `OFFICIAL_REVISION`。在 `fastest/` 下运行：

```powershell
pwsh -File .\scripts\generate_multikem_vectors.ps1 -Cases 10
python .\scripts\simulate.py --vectors .\build\vectors --cases 10
```

