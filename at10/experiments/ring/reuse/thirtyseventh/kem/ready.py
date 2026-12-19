"""第 37 轮。沿用第 36 轮的真值检查，增加转义总线位选。离线核对 Vivado 功能网表的 cmd_ready、空闲译码和已知重连反例。"""
import argparse
from itertools import product
from pathlib import Path
import re


def require(ok, message):
    if not ok:
        raise ValueError(message)


def logic(path):
    """只在 hqc_tri_kem 内按引脚提取 LUT 与状态寄存器，不依赖布局坐标。"""
    text = re.sub(r'/\*.*?\*/|//[^\n]*', '', path.read_text(), flags=re.S)
    modules = re.findall(r'\bmodule\s+hqc_tri_kem\s*\(.*?\bendmodule\b', text, re.S)
    require(len(modules) == 1, 'expected one hqc_tri_kem')
    top = modules[0]
    require(re.search(r'\boutput\s+cmd_ready\s*;', top), 'missing cmd_ready output')
    luts, state, enables = {}, {}, {}
    cell = r'\b(LUT[1-6]|FDRE)\s*#\s*\(\s*\.INIT\(\s*([0-9]+)\'([hb])([\da-fA-F]+)\s*\)\s*\)\s*\\?([^\s(]+)\s*\(([^;]+)\);'
    for kind, width, base, digits, name, body in re.findall(cell, top):
        # 布线后可能出现转义的总线名后跟独立位选，如反斜线 rs/win_data 空格 [12]。
        # 保留位选前的空格以区分转义标识符本身带下标的另一条线。
        port = r'\.(\w+)\(\s*\\?([^\s()]+(?:[ \t]+\[\d+\])?)\s*\)'
        pins = {pin: re.sub(r'[ \t]+', ' ', net) for pin, net in re.findall(port, body)}
        if kind == 'FDRE':
            last = re.fullmatch(r'out_last_reg\[([0-9])\]', name)
            if last:
                index = int(last[1])
                require(index not in enables and pins["C"] == "clk" and pins["R"] == "1'b0", name)
                enables[index] = pins["CE"]
            match = re.fullmatch(r'state_reg\[([0-3])\](?:_rep\w*)?', name)
            if match:
                require(pins['Q'] not in state and pins['C']=='clk', name)
                state[pins['Q']] = int(match[1])
            continue
        n = int(kind[-1])
        value = int(digits, 16 if base=='h' else 2)
        require(int(width)==1<<n and value.bit_length()<=int(width), name)
        out = pins['O']
        require(out not in luts, f'duplicate driver {out}')
        luts[out] = (name, value, tuple(pins[f'I{i}'] for i in range(n)))
    require(set(state.values()) == set(range(4)), 'expected four state bits')
    require('cmd_ready' in luts, 'missing LUT driver for cmd_ready')
    require(set(enables) == set(range(10)), 'missing out_last register')
    require(len(set(enables.values())) == 1 and enables[0] in luts, 'out_last enable')
    return luts, state, enables[0]


def evaluate(luts, net, values, visiting=()):
    if net in values:
        return values[net]
    require(net in luts and net not in visiting, f'unsupported input or loop at {net}')
    _, init, inputs = luts[net]
    index = sum(evaluate(luts, pin, values, visiting+(net,)) << i for i,pin in enumerate(inputs))
    return init >> index & 1


def verify(path, expect_rewire=False):
    luts, states, accept = logic(Path(path))
    name, _, inputs = luts['cmd_ready']
    # 反例的空闲译码被推到片内命令使能。由连接找到它，不能假定网名为 last_load。
    # out_last 只在 IDLE 接受合法命令时装载。沿 10 个寄存器的共同使能反查，
    # 兼容一级或多级译码，排除同样使用 start 和 cmd_ready 的地址控制逻辑。
    if expect_rewire:
        require(name.endswith('_rewire') and luts[accept][0].endswith('_rewire'), 'missing rewire pair')
    decoders = [net for net in set(inputs + luts[accept][2]) if net in luts and len(luts[net][2])==4
                and {states.get(pin) for pin in luts[net][2]}==set(range(4))]
    require(len(decoders)==1, 'expected one four-bit idle decoder')
    idle = decoders[0]
    decoded = [{pin:(s >> i)&1 for pin,i in states.items()} for s in range(16)]
    for code, wires in enumerate(decoded):
        require(evaluate(luts,idle,wires)==int(code==0), f'idle mismatch for state={code}')

    def mismatches(full):
        wrong, expected = set(), set()
        for mode, op, rst, code in product(range(4),range(4),range(2),range(16 if full else 2)):
            values = {'mode[0]':mode&1, 'mode[1]':mode>>1, 'op[0]':op&1, 'op[1]':op>>1,
                      'rst_n':rst, "1'b0":0, "1'b1":1}
            values.update(decoded[code] if full else {idle:code})
            free = code==0 if full else code==1
            legal = rst and mode!=3 and op!=3
            key = (mode,op,rst,code)
            if evaluate(luts,'cmd_ready',values) != int(legal and free):
                wrong.add(key)
            if expect_rewire and legal and not free:
                expected.add(key)
            if full:
                for start in (0,1):
                    values['start'] = start
                    require(evaluate(luts,accept,values)==int(legal and free and start),
                            f'internal enable mismatch {key}, start={start}')
        if wrong!=expected:
            raise ValueError(f'{len(wrong)}/{512 if full else 64} mismatches, unexpected (mode,op,rst_n,'
                             f'{"state" if full else "idle"}) = {min(wrong ^ expected)}')
        return len(wrong)

    return dict(driver=name, decoder=luts[idle][0], enable=luts[accept][0],
                abstract=mismatches(False), full=mismatches(True))


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('netlist',type=Path)
    cli.add_argument('--expect-rewire',action='store_true',help='仅复核已知错误样本 burst-unsafe')
    args = cli.parse_args()
    try:
        result = verify(args.netlist,args.expect_rewire)
    except (KeyError, OSError, ValueError) as error:
        cli.exit(1, f'FAIL {args.netlist}: {error}\n')
    label = 'PASS known faulty netlist' if args.expect_rewire else 'PASS'
    print(f"{label} {args.netlist.parent.name} {result['driver']}  "
          f"idle decode 16/16  cmd_ready mismatches {result['abstract']}/64, {result['full']}/512  "
          f"internal accept 1024/1024")
