# Official HQC-128 C oracle

`hqc_c_ref` is a project-local snapshot of the official HQC reference C
implementation at commit `161cd4fdf6b4a5198cf40b3a1243f9f27f13e03d`.
Only `src/`, `lib/`, the HQC-128 KAT files, `tests/kats/test_kat.c`, and the
top-level `CMakeLists.txt` are vendored.

`OFFICIAL_REVISION` is the trust manifest. Its first line is the upstream
commit and the remaining sorted lines are `SHA256  relative/path` entries for
every vendored file. Run `scripts/audit_official_model.ps1` before using the
oracle. The audit rejects revision, file-set, content-hash, HQC-128 parameter,
or generator-provenance drift.

The disposable upstream clone lives in ignored `.official-cache/hqc`. To
refresh intentionally, check out the required commit there, replace only the
documented vendor set, regenerate the sorted hash lines, and review the full
source diff before changing `OFFICIAL_REVISION`.

`scripts/run_official_kat.ps1` compiles the vendored reference implementation,
runs all 100 HQC-128 KAT cases, and compares both generated files byte for byte
with the vendored official KATs.
