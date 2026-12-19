"""验证三份原始物理实现出错的证据，防止把它列入可用硬件。"""
from score import BUILD, PROTECTED, R34, digest, load, require, zero_check
from physical.prepare import files
from physical.ready import verify


def inspect():
    for tag in sorted(PROTECTED):
        bad = BUILD/'physical'/(tag+'-unsafe')
        zero_check(bad,['synth'])
        old = {name:sha for sha,name in (r.split() for r in (bad/'sources.sha').read_text().splitlines())}
        for name,path in files(tag).items():
            require(old[name]==digest(path),name)
        require('Processed net cmd_ready. Rewired (signal push) last_load' in (bad/'route.log').read_text(),
                'missing output rewire evidence')
        verify(bad/'physical.v',True)
        print('CONFIRMED rejected', tag, 'cmd_ready rewire')
        if tag=='lut':
            continue  # 静态枚举直接拒绝了这条路线。
        t = bad/'gate'
        require(digest(bad/'physical.v')==load(t/'commands.json')['netlist'], 'failed netlist')
        require(digest(t/'tb_tri_kem.sv')==digest(R34/'tb/tb_tri_kem.sv'), 'different assertion')
        for i in range(12):
            log=(t/f'part{i:02d}.log').read_text()
            require(log.count('Fatal:')==1 and 'at time 7635000 ps\nbusy protocol\n' in log, i)
        print('CONFIRMED', tag, '12 protocol failures at 7635 ns')
    probe=(BUILD/'triage-burst/burst/probe.log').read_text()
    for label in ['E t_ns=166 ', 'P t_ns=7635 ']:
        event,=[s for s in probe.splitlines() if s.startswith('PROBE '+label)]
        require('state=0001 idle=0 expected=0 cmd_ready=1' in event and 'unknown=0' in event, event)


if __name__=='__main__':
    inspect()
