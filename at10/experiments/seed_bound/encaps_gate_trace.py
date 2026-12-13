"""Emit a conservative four-state simulation of the routed release cone.

Read a flattened physical netlist with Xilinx primitives kept opaque.
Treat every RAM read as unconstrained and start all registers uninitialized.
"""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys


def lut_expression(value, inputs):
    """Shannon expansion with Verilog's bitwise X-merge at each select."""
    if not inputs:
        return "1'b" + str(value)
    width = 1 << (len(inputs) - 1)
    lo = lut_expression(value & ((1 << width) - 1), inputs[:-1])
    hi = lut_expression(value >> width, inputs[:-1])
    if lo == hi:
        return lo
    return f'({inputs[-1]} ? {hi} : {lo})'


def emit(module, output, release_cycles=3400):
    def wire(b):
        if isinstance(b, int):
            return f'n{b}'
        if b in ('0', '1', 'x', 'z'):
            return "1'b" + b
        raise ValueError(b)

    cells = module['cells']
    ports = module['ports']
    sinks = ('busy', 'done', 'key_ready', 'ct_ready')
    primary = {b: (name, i) for name, p in ports.items() if p['direction'] == 'input'
               for i, b in enumerate(p['bits'])}
    driver = {}
    for name, cell in cells.items():
        for port, bits in cell['connections'].items():
            if cell['port_directions'][port] == 'output':
                for b in bits:
                    if isinstance(b, int):
                        if b in driver or b in primary:
                            raise ValueError(f'Multiple drivers of {b}')
                        driver[b] = name

    todo = [b for name in sinks for b in ports[name]['bits']]
    seen = set()
    nodes = set()
    while todo:
        b = todo.pop()
        if not isinstance(b, int):
            continue
        nodes.add(b)
        if b in primary:
            continue
        name = driver[b]
        if name in seen:
            continue
        seen.add(name)
        cell = cells[name]
        for port, bits in cell['connections'].items():
            if cell['port_directions'][port] == 'output':
                nodes.update(v for v in bits if isinstance(v, int))
            elif not cell['type'].startswith('RAM'):
                todo.extend(bits)

    lines = ['`timescale 1ns/1ps', 'module tb_encaps_gate_trace;',
             'bit clk, rst_n, start, key_valid; logic key_last;',
             'always #5 clk=~clk;']
    lines.extend(f'wire {wire(b)};' for b in sorted(nodes))
    controls = {'clk', 'rst_n', 'start', 'key_valid', 'key_last'}
    for b, (name, i) in primary.items():
        if b not in nodes:
            continue
        if name in controls:
            signal = name
        elif name == 'mode':
            signal = "1'b1" if i == 0 else "1'b0"
        elif name in ('ct_valid', 'ct_last'):
            signal = "1'b0"
        else:
            signal = "1'bx"
        lines.append(f'assign {wire(b)}={signal};')

    types = Counter()
    async_controls = set()
    registers = []
    for i, name in enumerate(sorted(seen)):
        cell = cells[name]
        kind = cell['type']
        types[kind] += 1
        params = cell['parameters']
        pins = cell['connections']

        def pin(p, bit=0):
            return wire(pins[p][bit])

        def assign(p, expr, bit=0):
            if isinstance(pins[p][bit], int):
                lines.append(f'assign {pin(p,bit)} = {expr};')

        if kind.startswith('RAM'):
            for p, bs in pins.items():
                if cell['port_directions'][p] == 'output':
                    for j in range(len(bs)):
                        assign(p, "1'bx", j)
            continue
        allowed = ({'INIT', 'IS_C_INVERTED'} if kind.startswith('FD')
                   else {'INIT'} if kind.startswith(('LUT', 'SRL')) else set())
        # Routed FDRE primitives may explicitly spell out non-inverted data/reset pins.
        if kind == 'FDRE':
            allowed.update(k for k in ('IS_D_INVERTED', 'IS_R_INVERTED')
                           if k in params and int(params[k], 2) == 0)
        if set(params) - allowed:
            raise ValueError(f'Unsupported primitive parameter on {kind}: {params}')
        if kind.startswith('LUT'):
            k = int(kind[3])
            init = int(params['INIT'], 2)
            ins = [pin(f'I{j}') for j in range(k)]
            if kind == 'LUT6_2':
                assign('O5', lut_expression(init & 0xffffffff, ins[:5]))
                assign('O6', lut_expression(init, ins))
            elif kind == 'LUT' + str(k):
                assign('O', lut_expression(init, ins))
            else:
                raise ValueError(kind)
        elif kind in ('MUXF7', 'MUXF8'):
            assign('O', f"{pin('S')} ? {pin('I1')} : {pin('I0')}")
        elif kind == 'CARRY4':
            carry = f"({pin('CI')} | {pin('CYINIT')})"
            for j in range(4):
                assign('O', f"{pin('S',j)} ^ {carry}", j)
                carry = f"({pin('S',j)} ? {carry} : {pin('DI',j)})"
                assign('CO', carry, j)
        elif kind in ('FDCE', 'FDPE', 'FDRE', 'FDSE'):
            control = {'FDCE':'CLR', 'FDPE':'PRE', 'FDRE':'R', 'FDSE':'S'}[kind]
            is_async = kind in ('FDCE', 'FDPE')
            if pins['C'] != ports['clk']['bits']:
                raise ValueError(f'Unexpected clock at {name}')
            edge = 'negedge' if int(params.get('IS_C_INVERTED','0'),2) else 'posedge'
            event = f'{edge} clk'
            active = pin(control)
            if is_async:
                event += f' or posedge {active}'
                async_controls.add(active)
            q = f'q{i}'
            level = "1'b1" if kind in ('FDPE','FDSE') else "1'b0"
            unknown = f"$isunknown({active}) ? 1'bx : " if is_async else ''
            lines.append(f'reg {q}; always @({event}) {q} <= {unknown}{active} ? {level} : '
                         f"({pin('CE')} ? {pin('D')} : {q});")
            registers.append((q, 1))
            assign('Q', q)
        elif kind == 'SRL16E':
            if pins['CLK'] != ports['clk']['bits']:
                raise ValueError(f'Unexpected shift clock at {name}')
            sr = f'sr{i}'
            address = ','.join(pin(f'A{j}') for j in (3,2,1,0))
            lines.append(f"reg [15:0] {sr}; always @(posedge clk) {sr} <= "
                         f"{pin('CE')} ? {{{sr}[14:0],{pin('D')}}} : {sr};")
            assign('Q', f'{sr}[{{{address}}}]')
            registers.append((sr, 16))
        else:
            raise ValueError(f'Unsupported cell {kind}')

    for name in sinks:
        lines.append(f"wire {name}={wire(ports[name]['bits'][0])};")
    # Compare complete sequential cubes at the same idle clock phase, including
    # every SRL stage. A known bit in the earlier cube must remain identically
    # known. RAMs have arbitrary outputs on both trajectories.
    width = sum(w for _, w in registers)
    lines.append(f'wire [{width-1}:0] retained; reg [{width-1}:0] prior, gap_cube, joined;')
    offset = 0
    for reg, w in registers:
        lines.append(f'assign retained[{offset} +: {w}]={reg};')
        offset += w
    # Nonblocking simultaneous writes at stable low clock restore a superset of
    # possible states. Reject any unintended asynchronous transition on restore.
    lines.append('task restore_join;')
    offset = 0
    for reg, w in registers:
        lines.append(f'{reg} <= joined[{offset} +: {w}];')
        offset += w
    lines.append('#1; if (retained !== joined) $fatal(1,"abstract state restore changed"); endtask')
    # The async controls must become known during reset and stay known at every
    # transition thereafter, so an X-sensitive asynchronous event cannot be lost.
    lines.append('bit check_async;')
    for signal in sorted(async_controls):
        lines.append(f'always @({signal} or check_async) if (check_async && $isunknown({signal})) '
                     f'$fatal(1,"unknown async control {signal}");')
    lines.append("""
    int gap_count, gap_max;
    task close_idle_gap;
        int iterations;
        bit subsumed;
        key_valid=0; key_last=1'bx; start=0;
        // An arbitrary number of complete stalled load cycles, including zero.
        iterations=0;
        do begin
            gap_cube=retained;
            @(negedge clk); #1;
            joined=1'bx ? gap_cube : retained;
            subsumed=(joined === gap_cube);
            restore_join();
            iterations++;
            if (iterations>$bits(retained)+1) $fatal(1,"idle closure failed");
        end while (!subsumed);
        gap_count++;
        if (iterations>gap_max) gap_max=iterations;
    endtask
    task apply_transfer(input int i);
        key_valid=i<277; key_last=i==277 ? 1'bx : (i==276); start=i==277;
        @(posedge clk);
        if (key_valid && key_ready !== 1) $fatal(1,"key load i=%0d ready=%b",i,key_ready);
        @(negedge clk); #1;
    endtask
    task transfer_after_gap(input int i);
        logic [$bits(retained)-1:0] initial_cube, immediate;
        if ($test$plusargs("continuous")) begin
            apply_transfer(i);
            return;
        end
        initial_cube=retained;
        apply_transfer(i);
        immediate=retained;
        key_valid=0; key_last=1'bx; start=0;
        joined=initial_cube;
        restore_join();
        @(negedge clk); #1;
        close_idle_gap();
        apply_transfer(i);
        joined=1'bx ? immediate : retained;
        restore_join();
    endtask
    initial begin
        repeat(5) @(negedge clk);
        #1; check_async=1;
        rst_n=1;
        @(negedge clk); #1;
        for (int job=0;job<2;job++) begin
            for (int i=0;i<=277;i++) transfer_after_gap(i);
            start=0;
            for (int age=0;age<RELEASE_CLOCKS;age++) begin
                if ({busy,done} !== 2'b10)
                    $fatal(1,"encaps job=%0d age=%0d busy=%b done=%b",job,age,busy,done);
                @(negedge clk); #1;
            end
            if ({busy,done} !== 2'b01) $fatal(1,"release job=%0d busy=%b done=%b",job,busy,done);
            @(negedge clk); #1;
            if ({busy,done} !== 2'b00) $fatal(1,"idle job=%0d",job);
            if (job == 0) prior=retained;
            else begin
                int known;
                known=0;
                for (int b=0;b<$bits(retained);b++)
                    if (!$isunknown(prior[b])) begin
                        known++;
                        if (retained[b] !== prior[b]) $fatal(1,"induction failed at state bit %0d",b);
                    end
                $display("ENCAPS INDUCTIVE IDLE PASS known=%0d state_bits=%0d",known,$bits(retained));
            end
        end
        $display("ENCAPS GATE TRACE PASS jobs=2 release=RELEASE_CLOCKS gap_closures=%0d max_iterations=%0d",
                 gap_count,gap_max);
        $finish;
    end
endmodule
""")
    output.write_text('\n'.join(lines).replace('RELEASE_CLOCKS', str(release_cycles)), encoding='ascii')
    return {'cells_in_cone':len(seen), 'cell_types':dict(sorted(types.items())),
            'state_bits':width, 'async_control_wires':sorted(async_controls)}


def verify(candidate, vivado, route_receipt=None):
    build = candidate.resolve() / 'build'
    checkpoint = build / 'routed.dcp'
    here = Path(__file__).resolve().parent
    def digest(path):
        return hashlib.sha256(path.read_bytes()).hexdigest()
    dcp_hash = digest(checkpoint)
    if route_receipt:
        receipt = json.loads(route_receipt.read_bytes())
        expected_hash = receipt['report_sha256']['routed.dcp']
        release_cycles = receipt['release_cycles']['ENC']
        if not receipt['kat']['encaps']['pass100'] or not receipt['best_verified_OOC']:
            raise ValueError('Candidate requires a matching routed working point and passing Encaps regression')
    else:
        receipt = json.loads((here.parents[1]/'docs/decaps-control.json').read_text())
        expected_hash = receipt['sha256']['routed.dcp']
        release_cycles = 3400
    if dcp_hash != expected_hash:
        raise ValueError('Checkpoint differs from the documented routed candidate')
    work = build / 'encaps_gate_proof'
    work.mkdir(exist_ok=True)
    def run(cmd, log):
        with (work/log).open('wb') as out:
            subprocess.run(cmd, cwd=work, stdout=out, stderr=subprocess.STDOUT, check=True)
    export = work/'export.tcl'
    export.write_text('open_checkpoint [lindex $argv 0]\n'
                      'write_verilog -mode funcsim -force physical.v\n', encoding='ascii')
    run([str(vivado), '-mode', 'batch', '-nojournal', '-source', str(export),
         '-tclargs', str(checkpoint)], 'export.log')
    yosys_script = ('read_verilog -lib +/xilinx/cells_sim.v; read_verilog -lib +/xilinx/cells_xtra.v; '
                    'blackbox =*; read_verilog -DGLBL -defer physical.v; hierarchy -check -top hqc_kem_top; '
                    'flatten; select hqc_kem_top; write_json -selected graph.json')
    yosys = shutil.which('yosys')
    cmd = [yosys] if yosys else [sys.executable, '-c',
        'import sys,yowasp_yosys; sys.exit(yowasp_yosys.run_yosys(sys.argv[1:]))']
    run([*cmd, '-Q', '-q', '-p', yosys_script], 'flatten.log')
    graph = json.loads((work/'graph.json').read_bytes())
    bench = work/'trace.sv'
    report = emit(graph['modules']['hqc_kem_top'], bench, release_cycles)
    if not (work/'work').exists():
        run(['vlib','work'], 'library.log')
    run(['vlog','-sv','trace.sv'], 'compile.log')
    run(['vsim','-c','-quiet','work.tb_encaps_gate_trace','-do','run -all; quit -f'], 'trace.log')
    transcript = (work/'trace.log').read_text(errors='replace')
    induction = re.search(r'^# ENCAPS INDUCTIVE IDLE PASS known=(\d+) state_bits=(\d+)$', transcript, re.M)
    checked = re.search(rf'^# ENCAPS GATE TRACE PASS jobs=2 release={release_cycles} gap_closures=556 max_iterations=(\d+)$',
                        transcript, re.M)
    if not induction or not checked or 'Fatal:' in transcript or 'Errors: 0' not in transcript:
        raise RuntimeError(f'Incomplete or failed gate proof: {work/"trace.log"}')
    report.update(routed_dcp_sha256=dcp_hash, generator_sha256=digest(Path(__file__)),
                  bench_sha256=digest(bench), transcript_sha256=digest(work/'trace.log'),
                  yosys=graph['creator'], release_cycles=release_cycles, closures=556,
                  max_closure_iterations=int(checked[1]), invariant_known_bits=int(induction[1]),
                  scope='reset followed by any positive number of Encaps jobs; 277 accepted key words '
                        'per job, arbitrary idle gaps, no concurrent ciphertext upload, mode=1')
    return report


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('candidate', type=Path)
    cli.add_argument('--vivado', required=True, help='Vivado 2022.2 executable or batch launcher')
    cli.add_argument('--route-receipt', type=Path, help='Candidate report with independent checkpoint digest and cycle budget')
    args = cli.parse_args()
    print(json.dumps(verify(args.candidate,args.vivado,args.route_receipt), indent=2))
