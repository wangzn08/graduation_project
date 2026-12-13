"""Run the full fixed-deadline KEM tests with isolated one-hot control sources."""
import argparse
import pathlib
import shutil
import sys
from types import SimpleNamespace
HERE=pathlib.Path(__file__).resolve().parent;ROOT=HERE.parents[1]
sys.path.insert(0,str(ROOT/'scripts'));import simulate
parser=argparse.ArgumentParser();parser.add_argument('--cases',type=int,default=1);args=parser.parse_args()
simulate.BUILD=ROOT/'build/control_onehot/run';simulate.BUILD.mkdir(parents=True,exist_ok=True)
shutil.copytree(ROOT/'rtl/data',simulate.BUILD.parent/'rtl/data',dirs_exist_ok=True)
sources=simulate.sources()
simulate.sources=lambda:[HERE/'onehot_seq.v' if p==ROOT/'rtl/kem/hqc_kem_seq_fast.v' else p for p in sources]
simulate.run(SimpleNamespace(decoder_stress=False,compile_only=False,vectors=None,cases=args.cases,first_case=0,operation='all'))
