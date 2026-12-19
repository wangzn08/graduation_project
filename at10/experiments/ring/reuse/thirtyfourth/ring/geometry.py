"""第 34 轮。穷举六库环乘的地址、移位、行拼接和六桶调度的整数模型。"""
from argparse import ArgumentParser
from array import array
from collections import Counter
from hashlib import sha256
from itertools import product
from pathlib import Path

HERE = Path(__file__).resolve().parent
# n、最后一行起点、末字地址、额外写入字、末字掩码、论文/密钥/加密重量
CASES = (
    (17669, 16928, 138, 5, 0x1f, (66, 67, 76)),
    (35851, 35328, 280, 5, 0x7ff, (100, 101, 114)),
    (57637, 57408, 450, 6, 0x1fffffffff, (131, 132, 150)),
)
SOURCES = {
    'fetch': ('976752329645c769eb57e05e3c6249c9425ce578cec885f2f9ab206d7f525e51',
              '8a85d6b137bf0e88be9bc51f1b014c61d3e69779a7303217e6d597968ab2e9df'),
    'plan': ('47962e70fb7629bf02598fdbc2d172e5fac62bc0be0a3741a6622150b4ebb4f8',),
    'product': ('c1d14e4ade16b580dbe733178c910d243913b58546b88a04af03e44b0f691604',),
    'select': ('00645f8299548130b62e4253a592607f8e7d84af57a2f8ea14aedefff8b645fb',),
}


def bind(root):
    names = (HERE/'sources.f').read_text().splitlines()
    assert names == [f'rtl/shared/multiplier/hqc_six_{key}.sv' for key in SOURCES]
    for name, allowed in zip(names, SOURCES.values(), strict=True):
        fingerprint = sha256((root/name).read_bytes()).hexdigest()
        assert fingerprint in allowed, (name, 'review geometry for changed RTL', fingerprint)
        print(f'{fingerprint}  {name}')


def coarse():
    """按 LUT6_2 的两段真值表检查局部转向，再以 CRT 地址还原整字路由。"""
    def lut(init, pins):
        return ((init >> pins) & 1) | (((init >> (pins+32)) & 1) << 1)

    for turns, pick in enumerate((3, 6, 12, 9)):
        for x in range(16):
            u = x & ~((pick << 2) | (pick >> 2))
            v = x & ~pick
            low, high = [lut(0xFAFAFFCCFFCCFAFA, bits | ((turns & 1) << 4)) for bits in (u, v)]
            assert low | (high << 2) == ((x | x << 4) >> turns) & 15
    for shift, x in product(range(4), range(8)):
        pair = lut(0x00AAF0CC00F0CCAA, x | shift << 3)
        last = (x >> 2, x, x >> 1, 0)[shift] & 1
        assert pair | (last << 2) == (0 if shift == 3 else ((x | x << 3) >> shift) & 7)
    inverse = {(i % 3, i % 16): i for i in range(48)}
    for turn in range(64):
        rem = sum(((x >> turn) & 1) << k
                  for k, x in enumerate((0x2492492492492492, 0x4924924924924924)))
        assert rem == turn % 3
        for i in range(48):
            digit = i % 4
            carry = (turn & 3) > 3-digit
            column = 4*((i//4 + turn//4 + carry) % 4) + (digit+turn) % 4
            assert inverse[(i+rem) % 3, column] == (i+turn) % 48


def drain():
    """穷举每桶为空或保存任一合法码的组合，并模拟尾部五次写入。"""
    rescue = Counter()
    states = transitions = 0
    for choices in product(*([(None, 0, 1, 2)]*5 + [(None, 0)])):
        states += 1
        codes = {i: 3*i+r for i, r in enumerate(choices) if r is not None}
        for incoming in range(16):
            occupied = codes.copy()
            old = occupied.pop(incoming//3, None)
            if old is None:
                occupied[incoming//3] = incoming
                emitted = []
            else:
                emitted = [incoming, old]
                assert abs(incoming-old) <= 2
            assert sorted([*occupied.values(), *emitted]) == sorted([*codes.values(), incoming])
            transitions += 1
        occupied = codes.copy()
        emitted = []
        for step in range(5):
            if step == 0 and len(occupied) == 6:
                gaps = [(codes[(i+1) % 6]-codes[i]) % 16 for i in range(6)]
                eligible = [choices[i+1] < choices[i] for i in range(5)] + [choices[0] < 2]
                assert sum(gaps) == 16 and eligible == [g <= 2 for g in gaps] and any(eligible)
                first = eligible.index(True)
                a, b = occupied.pop((first+1) % 6), occupied.pop(first)
                rescue[a, b] += 1
                emitted.extend([a, b])
            elif occupied:
                emitted.append(occupied.pop(min(occupied)))
        assert not occupied and sorted(emitted) == sorted(codes.values())
    assert states == 2048 and transitions == 32768
    print(f'PASS bucket_states={states} transitions={transitions}')
    return rescue


def pairs():
    """低四位和是否回绕决定相对移量。相同行首在两路中抵消。"""
    rescue = drain()
    gaps = Counter()
    for (a, b), multiplicity in rescue.items():
        gaps[(a-b) % 16] += multiplicity
    assert set(gaps) == {1, 2} and sum(gaps.values()) == 243

    same = [(a, b) for a, b in product(range(16), repeat=2) if a//3 == b//3]
    assert all((13 * (5*j)) % 16 == j for j in range(16))
    for n, *_ in CASES:
        seen = set()
        for sort, choices in ((True, same), (False, rescue)):
            for (x, y), wx, wy in product(choices, (0, 1), (0, 1)):
                # 同码且仅一方回绕时，回绕方位置较大。同码同侧时交换不影响余数。
                tie = wx < wy if n == 35851 else wx > wy
                swap = sort and (x < y or (x == y and tie))
                sx, sy = (-5*x + wx*n) % 16, (-5*y + wy*n) % 16
                a, b = (sy, sx) if swap else (sx, sy)
                delta = (b-a) % 16
                u, v = (6 if delta & 8 else 0), (5 if delta & 1 else 0)
                assert (a-u) % 16 == (b-v) % 16
                seen.add(delta)
        assert seen == {0, 5, 10, 15}
    print(f'PASS rescue=243 gap1={gaps[1]} gap2={gaps[2]} ordered_same_bucket={len(same)}')


def schedules():
    states = {(0, 0)}
    count = max_read = max_written = 0
    for w in range(1, 151):
        states = {(mask ^ bit, formed + bool(mask & bit))
                  for mask, formed in states for bit in (1, 2, 4, 8, 16, 32)}
        if w < 66:
            continue
        assert len(states) == 32
        used = set()
        read = w//2 + 1 + w % 2 + 1  # last_step 包含末槽，槽号从零开始
        for mask, formed in states:
            left = mask.bit_count()
            extra = int(mask == 63)
            singles = left - 2*extra
            assert w == 2*(formed + extra) + singles
            assert singles <= 4 + w % 2
            used.add(formed + extra + singles)
            assert formed + extra + singles <= read <= formed+5 <= 80
            max_written = max(max_written, formed+5)
            count += 1
        assert max(used) == read == (w+1)//2 + 2
        max_read = max(max_read, read)
    assert (count, max_read, max_written) == (2720, 77, 80)
    print(f'PASS weights=66..150 states={count} max_read={max_read} max_written={max_written}')


def pages(n, tail, extension):
    """每个输入位贴上唯一的 16 位标签。65535 代表填充或未写单元。"""
    invalid = b'\xff\xff'
    assert array('H').itemsize == 2
    labels = array('H', range(n)).tobytes()
    edge = n % 128
    raw = labels + invalid*(128-edge)
    count = tail+1+extension
    assert (count-1)*128 < n+741 <= count*128
    mem = {}
    for k in range(count):
        if k < tail:
            word = raw[256*k:256*(k+1)]
        else:
            part = k-tail
            assert part < 7
            prefix = raw[256*part:256*(part+1)]
            low = raw[256*k:256*k+2*edge] if part == 0 else seam
            word = low + prefix[:2*(128-edge)]
            seam = prefix[2*(128-edge):]
        page, bank = divmod(k, 6)
        assert page <= 76 and len(word) == 256
        mem[page, bank] = word

    def column(page, col):
        data = b''
        for lane in range(3):
            bank, byte = divmod(3*col+lane, 16)
            word = mem.get((page, bank), invalid*128)
            data += word[16*byte:16*(byte+1)]
        return data

    cache = [[column(p, c) for c in range(32)] for p in range(n//768+2)]
    ideal = labels + labels[:2*741]
    assert b''.join(map(b''.join, cache))[:len(ideal)] == ideal
    return cache, ideal


def windows(n, tail, extension):
    cache, ideal = pages(n, tail, extension)
    crosses = wraps = borrows = 0
    for start in range(n):
        page, upper = divmod(start >> 8, 3)
        phase = upper*256 + (start & 255)
        assert (page, phase) == divmod(start, 768)
        # 地址每 24 位才变化。借位只改变粗移量。
        if phase % 24 == 0:
            banks = b''.join(cache[page + ((phase >> 3) >= 3*(c+1))][c] for c in range(32))
            doubled = banks + banks
        want = ideal[2*start:2*(start+742)]
        crosses += phase+742 > 768
        wraps += start+742 > n
        for fix in (0, 5, 6):
            borrow = (start & 15) < fix
            turn = (phase//16 - borrow) % 48
            fine = (start-fix) % 16
            rot = doubled[32*turn:32*turn+1536]
            merged = rot[2*fix:2*(fix+757)]
            partial = merged[2*(fine & 3):2*((fine & 3)+754)]
            aligned = partial[2*(fine & 12):2*((fine & 12)+742)]
            assert aligned == want, (n, start, fix, turn, fine)
            borrows += borrow
    assert wraps == 741
    return crosses, wraps, borrows


def rows(n, last, tail, mask):
    origins = range(0, last+1, 736)
    assert origins[-1] == last and 0 < n-last <= 742 < n-last+736
    assert tail == n//128 and mask == (1 << (n % 128)) - 1
    stream = []
    prior = [None]*96
    for row, origin in enumerate(origins):
        for p in range(n):
            raw = (origin-p) & 0x1ffff
            norm = (raw+n) & 0xffff if raw & 0x10000 else raw
            assert norm == (origin-p) % n, (n, origin, p)
        # 行内标签是输出位次序。None 为补零，与任何有效位都不同。
        tile = list(range(origin, origin+742)) + [None]*26
        carry, prior = prior, tile[640:736]
        align = row % 4
        for seg in range(7):
            addr = len(stream)//128
            chunk = tile[:128] if seg < 6 else [None]*128
            word = carry[32*(align-1):] + chunk[:32*align] if align else chunk
            assert len(word) == 128 and addr <= tail
            if addr == tail:
                assert origin == last
                word = [bit if mask >> j & 1 else None for j, bit in enumerate(word)]
            stream.extend(word)
            tile, carry = tile[128:] + [None]*128, chunk[32:]
            end = seg == (5 if align else 4)
            if addr == tail or (end and not (n == 17669 and addr == 137)):
                break
        assert len(stream) == ((origin+736)//128*128 if origin < last else (tail+1)*128)
    assert stream == list(range(n)) + [None]*(128-n % 128)
    return len(origins), seg+1


def main(root):
    if not __debug__:
        raise RuntimeError('必须启用断言，请去掉 -O 或 PYTHONOPTIMIZE')
    bind(root)
    coarse()
    pairs()
    schedules()
    checks = total = 0
    for level, (n, last, tail, extra, mask, weights) in zip((1, 3, 5), CASES, strict=True):
        crossed, wrapped, borrowed = windows(n, tail, extra)
        height, emits = rows(n, last, tail, mask)
        print(f'PASS HQC-{level} n={n} rows={height} last={last}+{n-last} '
              f'final_words={emits} words={tail+1} writes={tail+1+extra} '
              f'cross_page={crossed} cross_ring={wrapped} borrow={borrowed}')
        for w in weights:
            read = (w+1)//2 + 2
            print(f'  weight={w} slots={read} issues={height*read}')
        checks += n*height
        total += n
    print(f'PASS origin_position={checks} starts={total} windows={3*total} labels={742*3*total}')


if __name__ == '__main__':
    cli = ArgumentParser(description=__doc__)
    cli.add_argument('--snapshot', type=Path, default=HERE.parent, help='包含 rtl/ 的完整快照根目录')
    main(cli.parse_args().snapshot)
