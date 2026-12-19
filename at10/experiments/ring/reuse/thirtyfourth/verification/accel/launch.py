"""第 34 轮。快照中的正式 RTL 保持原样，向量等价实现单独编译至 TAG/fast。"""
from copy import copy
from pathlib import Path
from tempfile import TemporaryDirectory
from vector import generate
from common import identity,require
from check import verify
from run import run


def select(args,suite):
    result=copy(args)
    result.trial=args.trial/'fast'
    result.suite=suite
    return result


def compare(original, fast):
    paths=[f'smoke/part{i:02d}/run.log' for i in range(original['shards'])]
    def events(p):
        return [s for s in p.read_text().splitlines()
                if s.startswith(('TIMING ','VECTOR ','PASS ','TRI KEM PASS','CONTROL '))]
    for rel in paths:
        require(events(fast.parent/rel)==events(fast/rel), (rel,'RTL versus fast mismatch'))


def launch(args):
    smoke=copy(args)
    smoke.suite='smoke'
    reference=verify(smoke,live=True)
    require(identity(args.snapshot)['rtl_sha256']==reference['rtl_sha256'], 'wrong frozen design')
    with TemporaryDirectory(dir=args.trial,prefix='.generate-') as tmp:
        scratch=Path(tmp)/'generated'
        generate(args.trial/'snapshot',scratch)
        for suite in ('smoke','full'):
            active=select(args,suite)
            active.snapshot=scratch
            active.rtl_sha256=None
            active.parts=reference['shards'] if suite=='smoke' else args.parts
            run(active)
            if suite=='smoke':
                compare(reference,active.trial)
                print('PASS fast and original smoke matched, every event',flush=True)


if __name__=='__main__':
    from common import arguments
    from argparse import ArgumentParser
    cli=ArgumentParser(description=__doc__)
    cli.add_argument('--snapshot',type=Path,required=True)
    cli.add_argument('--parts',type=int,default=12)
    cli.add_argument('--jobs',type=int,default=12)
    cli.add_argument('--resume',action='store_true')
    args=arguments(cli)
    require(args.jobs>0 and 1<=args.parts<=100, 'invalid shard count')
    launch(args)
