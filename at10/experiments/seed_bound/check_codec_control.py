"""Verify the candidate codec's payload-independent handshake using the WB service lemma."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys


HERE = Path(__file__).resolve().parent
TOP = 'hqc_codec_hybrid_kem'
BASIS = 'rtl/decaps/decoding/rs/hqc_wb_basis_scheduled.v'
PROVED_BASIS = '924082cef3326d304c7e31d79c4a0018f329641144a3f94857ae65ab8cb1cb0e'
BASIS_INSTANCE = 'u_impl.u_rs.u_front.u_basis.'
CONTROL = ('in_ready', 'out_keep', 'out_valid', 'out_last', 'busy', 'done')


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def elaborate(design):
    receipt = HERE.parents[1] / 'docs/bitmap-port-routed.json'
    sources = json.loads(receipt.read_text())['sources']
    for name, expected in sources.items():
        if digest(design/name) != expected:
            raise ValueError(f'Routed source mismatch: {name}')
    if sources[BASIS] != PROVED_BASIS:
        raise ValueError('Update and verify the WB service lemma for this source')
    files = (design/'rtl/sources.f').read_text().splitlines()
    inputs = ' '.join('../' + name for name in files
                      if any(s in name for s in ('/codec/', '/encoding/', '/decoding/')))
    script = (f'read_verilog -defer {inputs}; hierarchy -check -top {TOP} -chparam HQC51 1; '
              'proc; flatten; opt; memory -nomap; opt; check -assert; write_json codec-control.json')
    tool = shutil.which('yosys')
    cmd = [tool] if tool else [sys.executable, '-c',
        'import sys,yowasp_yosys; sys.exit(yowasp_yosys.run_yosys(sys.argv[1:]))']
    subprocess.run([*cmd, '-Q', '-q', '-l', 'codec-control-yosys.log', '-p', script],
                   cwd=design/'build', check=True)
    return design/'build/codec-control.json'


def input_cones(module, use_service):
    # One output bit conservatively depends on every input bit of its cell,
    # even for storage. Following feedback to a fixed point includes past cycles.
    drivers = {}
    for cell in module['cells'].values():
        if not cell['type'].startswith('$'):
            raise ValueError(f"Unexpected opaque cell: {cell['type']}")
        inputs = set()
        outputs = set()
        for port, bits in cell['connections'].items():
            direction = cell['port_directions'][port]
            if direction not in ('input', 'output'):
                raise ValueError(f'Unknown port direction: {direction}')
            dst = inputs if direction == 'input' else outputs
            dst.update(b for b in bits if isinstance(b, int))
        for bit in outputs:
            if bit in drivers:
                raise ValueError(f'Multiple drivers for {bit}')
            drivers[bit] = inputs

    if use_service:
        def instance_bits(port):
            return {b for b in module['netnames'][BASIS_INSTANCE + port]['bits'] if isinstance(b, int)}
        # After initialization these five control responses depend only on the
        # handshakes and reset. Leave every payload output of the instance intact.
        dependencies = set().union(*(instance_bits(n) for n in ('clk', 'rst_n', 'init', 'step_valid', 'peek_valid')))
        for port in ('step_ready', 'step_index', 'step_done', 'busy', 'peek_done'):
            bits = instance_bits(port)
            if not bits or bits & dependencies:
                raise ValueError(f'Unexpected service interface: {port}')
            for bit in bits:
                drivers[bit] = dependencies
    ports = module['ports']
    primary = {b: n for n, p in ports.items() if p['direction'] == 'input' for b in p['bits']}
    cones = {}
    for name, port in ports.items():
        if port['direction'] != 'output':
            continue
        pending = list(port['bits'])
        reached = set()
        while pending:
            bit = pending.pop()
            if not isinstance(bit, int) or bit in reached:
                continue
            reached.add(bit)
            if bit not in primary:
                pending.extend(drivers[bit] - reached)
        cones[name] = sorted({primary[b] for b in reached if b in primary})
    return cones


def verify(design):
    netlist = elaborate(design)
    data = json.loads(netlist.read_bytes())
    if set(data['modules']) != {TOP}:
        raise ValueError('Expected one completely flattened codec')
    raw = input_cones(data['modules'][TOP], False)
    cones = input_cones(data['modules'][TOP], True)
    payload = {'in_word', 'in_keep'}
    if any(payload.intersection(cones[name]) for name in CONTROL):
        raise ValueError('Codec handshake still depends on payload')
    if not all('in_word' in cones[name] for name in ('out_word', 'uncorrectable')):
        raise ValueError('Positive control failed: decoded data and status must retain payload')
    return dict(tool=data['creator'], basis_sha256=PROVED_BASIS, netlist_sha256=digest(netlist),
                control_outputs=CONTROL, input_cones=cones, raw_done_cone=raw['done'],
                scope='equal reset, clock and handshake inputs imply equal codec handshake histories')


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('candidate', type=Path)
    result = verify(cli.parse_args().candidate.resolve())
    print(json.dumps(result, indent=2))
