# Task 1 Evidence Report

## Status

`DONE_WITH_CONCERNS`

The exact required official revision is pinned and independently reproducible.
The existing production top/sampler regression provides the required migration
RED baseline against the new official vectors. The pinned vectors were not
changed to accommodate the pre-migration production implementation.

## Worktree

- Worktree: `E:\code\hqc_vivado\.worktrees\hqc128-paper-beating`
- Branch: `codex/hqc128-paper-beating-impl`
- Starting implementation HEAD: `5d4578f`
- Migration-plan resolution HEAD: `24845b5`
- Required upstream revision: `161cd4fdf6b4a5198cf40b3a1243f9f27f13e03d`
- `tmp/` remained unrelated and unstaged.

## Vendor Verification

The ignored cache was at the required detached revision. A recursive
file-by-file comparison verified that all 62 permitted vendored files match
the cache byte for byte (`EXPECTED_FILES=62`, `ACTUAL_FILES=62`,
`VENDORED_MATCH=YES`). `OFFICIAL_REVISION` records the exact commit followed
by all 62 sorted SHA-256 entries.

Initial RED evidence:

```text
audit_official_model.ps1
FAIL: Missing project_v1/golden/OFFICIAL_REVISION
```

Final audit evidence:

```text
STATUS=PASS
SOURCE_FILE_COUNT=62
HASH_MANIFEST=verified
RS_POLY_COEFS=89
GENERATOR_CLEAN_RTL_REFERENCE=absent
```

The generated full audit is in
`project_v1/reports/official_model_audit.txt`.

## Official KAT

Command:

```powershell
& .\project_v1\scripts\run_official_kat.ps1
```

Result:

```text
BYTE_MATCH PQCkemKAT_2321.req SHA256=6ae569cc0da65d85b87b4c902ce7f42a89038dcbb1628af2b0e3a9c6f1a0cb5f
BYTE_MATCH PQCkemKAT_2321.rsp SHA256=3e3bac0781bed55180f801c63374befe831059cc1c59b02458be0d07b5a3edd0
OFFICIAL_KAT_CASES=100
STATUS=PASS
```

## Module Vectors

`gen_module_vectors.c` compiled with GCC C11, `-O2 -Wall -Wextra`, the pinned
HQC-128 common/reference sources, and the exact vendored FIPS-202 source.
All required modes completed:

```text
GENERATED mode=keccak cases=103
GENERATED mode=sponge cases=100
GENERATED mode=sampler cases=100
GENERATED mode=sparse_mul cases=100
GENERATED mode=codec cases=100
```

Manifest validation:

```text
MANIFEST_PASS mode=keccak cases=103 case_lines=103 files=207
MANIFEST_PASS mode=sponge cases=100 case_lines=100 files=201
MANIFEST_PASS mode=sampler cases=100 case_lines=300 files=901
MANIFEST_PASS mode=sparse_mul cases=100 case_lines=100 files=301
MANIFEST_PASS mode=codec cases=100 case_lines=100 files=1002
```

Each case line names its input and expected files. Sampler case lines also
record exact random-stream byte and 64-bit word counts. The sampler generator
independently derives the consumed stream and rejects any disagreement with
the official C support functions. Codec cases include direct corrupted RS
inputs plus noisy RM inputs and official decoded outputs; the separate RM table
covers all 256 symbols.

## KEM Vectors

Command:

```powershell
& .\project_v1\scripts\generate_multikem_vectors.ps1 -Cases 10
```

Result: PASS. Ten coherent keygen/encaps/decaps vectors and ten FO-reject
vectors were generated from `project_v1/golden/hqc_c_ref`. Valid/reject key
prefixes were:

```text
00 89d7/dd8a   01 5c17/c931   02 fd8d/190c   03 b061/5ce4
04 cb07/57a1   05 c3c3/384e   06 cc83/1c78   07 192a/782e
08 88a8/6b37   09 8465/e258
```

## Required Migration RED Baseline

Command:

```powershell
& .\project_v1\scripts\run_modelsim_multikem.ps1 -Cases 10
```

Compilation completed with zero errors. As required by the updated Task 1
brief, the pre-migration production top/sampler was run against the pinned
vectors. It reached the expected RED baseline in case 0 during keygen, before
FO rejection:

```text
MISMATCH s 0 got 7319ef8a6bbde024 exp 2376e792bcda3bc7
MISMATCH: 277 (keygen)
case_00 failed: normal=0 reject=0
```

Root-cause evidence:

- The pre-migration production result `7319ef8a6bbde024` exactly matches the
  preexisting case-00 vector in the primary worktree.
- The mandated revision produces `2376e792bcda3bc7`.
- The snapshot previously used by the production sampler is not the mandated
  revision's byte content for the sampler path.
- Old `src/common/symmetric.c` SHA-256:
  `eadfc79ebd37cb04291c7a06494ed8a065dce57938015683f311e851a8e1671b`.
- Mandated `src/common/symmetric.c` SHA-256:
  `e97a36b5ffebec9c9eaedf92a35bbefe5f50097d9e9589ad4fadc989d4a87b8d`.
- Old `src/ref/vector.c` SHA-256:
  `deb4def6048cc1bce29f5df5101e3363d9c8a96a5985e9f5ce207c186d6b7f43`.
- Mandated `src/ref/vector.c` SHA-256:
  `5172b536042fc892fc8b3f788eae9956061d21b0efba57de051b74a690ffe186`.

The semantic differences are material: the older `xof_get_bytes` rounded
partial requests to eight-byte squeezes, and the older SUPPORT1 sampler formed
24-bit candidates in big-endian byte order. Revision
`161cd4fdf6b4a5198cf40b3a1243f9f27f13e03d` squeezes exact request lengths and
forms candidates in little-endian byte order. Therefore the pre-migration
production sampler cannot match both snapshots for the same seed.

Deferred GREEN gates are explicit:

- Task 4 must make the new Sponge pass the official sponge module vectors.
- Task 5 must make the new Sampler pass the official sampler module vectors.
- Task 12 must make all ten normal KEM and ten FO-reject cases pass before the
  production top is switched.

## Commit State

Task 1 is eligible to commit with the migration RED baseline recorded. The
known production mismatch is deferred to Tasks 4, 5, and 12 by the updated
binding brief; it is not a Task 1 failure.

Fresh verification on migration-plan HEAD `24845b5` reproduced every PASS and
the expected first RED mismatch shown above. The final Task 1 commit is created
only after the staged-file review described in the session evidence.
