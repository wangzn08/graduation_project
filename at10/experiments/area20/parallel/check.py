"""Cross-check parallel trials using independent regeneration and Vivado/KAT log hashes."""
from datetime import datetime
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile

here = Path(__file__).resolve().parent
root = here.parents[2]
trials = {
    "pair384": (384, [3220, 6120, 11100], ""),
    "over384": (384, [3110, 5870, 10640], "--overlap --block-tables --encode-rom"),
    "fold384": (384, [3110, 5870, 10640], "--overlap --small-ram --fold-mask --gf-terms"),
    "quad512": (512, [2110, 4070, 6830], "--quad --small-ram --overlap"),
}
checks = {}
if not __debug__:
    raise RuntimeError("Run without -O to retain consistency checks")

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

for trial, (width, cycles, options) in trials.items():
    flags = options.split()
    folder = root/("build/area20_"+trial)
    receipt = f"area20-{trial}-routed.json"
    r = json.loads((root/"docs"/receipt).read_bytes())
    with tempfile.TemporaryDirectory(dir=root/"build") as temp:
        replica = Path(temp)/"replica"
        subprocess.run([sys.executable, str(here/"prepare.py"), str(replica), "--width", str(width),
                        "--cycles", *map(str, cycles), *flags], check=True)
        for name, sha in r["sources"].items():
            assert digest(folder/name) == digest(replica/name) == sha, (trial, name)
    build = folder/"build"
    for name, sha in r["report_sha256"].items():
        assert digest(build/name) == sha, (trial, name)
    assert set(r["kat"]) == {"keygen", "encaps", "decaps", "decaps_reject"}
    for item in r["kat"].values():
        assert item["pass100"] and item["samples"] == 100
        assert digest(build/item["log"]) == item["sha256"]
    assert [r["release_cycles"][op] for op in ("KG", "ENC", "DEC")] == cycles
    assert r["best_verified_OOC"] and r["DSP"] == 0
    entry = dict(routed_receipt=receipt, width=width, options=[flag[2:] for flag in flags],
                 reproduced_source_files=len(r["sources"]), modules={}, supplementary={})
    transcript = folder/"route.txt"
    journal = folder/"vivado.jou"
    log = transcript.read_text(errors="replace")
    fmt = "%a %b %d %H:%M:%S %Y"
    start = re.search(r"^# Start of session at: (.+)$", journal.read_text(errors="replace"), re.M)
    finish = re.search(r"Exiting Vivado at (.+)\.\.\.", log)
    elapsed = datetime.strptime(finish[1].strip(), fmt) - datetime.strptime(start[1].strip(), fmt)
    stages = {cmd: re.search("^"+cmd+r":.*?elapsed = (\d+:\d+:\d+)", log, re.M)[1]
              for cmd in ("synth_design", "place_design", "route_design")}
    entry["vivado_wall_time"] = dict(stages_hms=stages, total_seconds=int(elapsed.total_seconds()),
                                     route_log_sha256=digest(transcript), journal_sha256=digest(journal))
    targets = {"u_mem", "u_mul", "u_codec", "u_sponge", "u_sampler", "u_public_r2",
               "u_rng_replay", "u_seed", "u_y_idx", "g_encode.u_encoder", "u_msg",
               "g_packed_output.u_host_result"}
    for line in (build/"ooc_area_hier.rpt").read_text().splitlines():
        if not line.startswith("|       "):
            continue
        cells = [c.strip() for c in line.strip("|").split("|")]
        if cells[0] in targets:
            lut, logic, mem, srl, ff, r36, r18, dsp = map(int, cells[2:])
            entry["modules"][cells[0]] = dict(LUT=lut, FF=ff, BRAM36=r36, BRAM18=r18, DSP=dsp)
    assert {"u_mul", "u_sponge", "u_codec", "u_sampler", "u_mem"} <= entry["modules"].keys()
    tests = {
        "combined-budget": "# BUDGET ",
        "keygen-budget": "# BUDGET ",
        "decoder-stress": "# HQC51 DECAPS DECODER STRESS PASS:",
        "support2-stress": "# HQC51 ENCAPS SUPPORT2 STRESS PASS:",
        "public-first": "# JOIN PASS",
        "shared-ct": "# HQC51 SHARED_CT PASS:",
        "word_edges/edges": "# MULTIPLIER PASS cases=77",
    }
    if "--encode-rom" in flags:
        tests["encode"] = "# ENCODE ROM PASS cases=384"
    if "--gf-terms" in flags:
        tests["gf-register"] = "# GF REGISTER PASS pairs=65536"
    for name, marker in tests.items():
        log = build/(name+".log")
        text = log.read_text(errors="replace")
        markers = [v for v in text.splitlines() if v.startswith(marker)]
        assert "# Errors: 0," in text and "Fatal:" not in text, (trial, name)
        expected = {"combined-budget": 6, "keygen-budget": 8}.get(name, 1)
        assert len(markers) == expected, (trial, name)
        if name == "combined-budget":
            assert all(m.endswith(f"release={cycles[0]}") for m in markers)
        entry["supplementary"][name] = dict(sha256=digest(log), markers=markers)
        if name == "keygen-budget":
            # Deliberately forcing rejections can exceed the configured deadline.
            # These words are injected at the sampler, not produced from a master seed.
            entry["injected_late_keygen"] = [
                m for m in markers if not m.endswith(f"release={cycles[0]}")
            ]
        if name == "support2-stress":
            profiles = [v for v in text.splitlines() if v.startswith("# ENC_PROFILE ")]
            assert len(profiles) == 2
            entry["supplementary"][name]["profiles"] = profiles
    proof = json.loads((folder/"enc-proof.json").read_bytes())
    assert proof["routed_dcp_sha256"] == r["report_sha256"]["routed.dcp"]
    assert proof["release_cycles"] == r["release_cycles"]["ENC"]
    assert proof["generator_sha256"] == digest(root/"experiments/seed_bound/encaps_gate_trace.py")
    assert proof["transcript_sha256"] == digest(build/"encaps_gate_proof/trace.log")
    entry["Encaps_proof"] = proof

    period = r["best_verified_OOC"]["period_ns"]
    timing = (build/r["best_verified_OOC"]["report"]).read_text(encoding="utf8")
    entry["critical_path"] = {
        k: re.search(rf"^  {k}:\s+(\S+)", timing, re.M)[1]
        for k in ("Source", "Destination")
    }
    elapsed = sum(cycles)*period/1000
    total = r["eSlice"]*elapsed/1000
    assert abs(sum(r["AT_by_operation_eSlice_ms"].values())-total)<1e-6
    entry["time_us"] = elapsed
    entry["AT_eSlice_ms"] = total
    entry["ratio_to_Zhang_Table_IV"] = total/(9492*(4767+9112+12361)/194000)
    checks[trial] = entry
    print(trial, r["LUT"], r["FF"], r["BRAM36"]+r["BRAM18"]/2, period, elapsed, total)

(root/"docs/area20-parallel-checks.json").write_text(
    json.dumps(checks, indent=2, ensure_ascii=False)+"\n", encoding="utf8")
