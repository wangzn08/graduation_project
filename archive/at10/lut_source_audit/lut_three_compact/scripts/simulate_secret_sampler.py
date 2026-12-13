"""Run the independent fixed-work HQC-1 sampler comparison."""
import subprocess
import sys

from simulate import ROOT, tool

def main():
    workdir = ROOT / 'build/secret_sampler'
    workdir.mkdir(parents=True, exist_ok=True)
    def modelsim(name, *args):
        subprocess.run([str(tool(name)), *map(str,args)], cwd=workdir, check=True)

    subprocess.run([sys.executable, str(ROOT/'c_ref/generators/model_hqc51_secret_sampler.py'),
                    '--vectors', str(workdir)], check=True)
    if not (workdir/'work').exists():
        modelsim('vlib','work')
    modelsim('vlog','-vlog01compat',*sorted((ROOT/'rtl/secret_sampler').glob('*.v')))
    modelsim('vlog','-sv',ROOT/'tb/tb_hqc51_secret_sampler.sv')
    for limb in (0,32,64):
        for gapped in (0,1):
            log = workdir/f'limb_{limb}_gap_{gapped}.log'
            plusargs = ('+gapped',) if gapped else ()
            modelsim('vsim','-c','-quiet',f'-gLIMB_W={limb}','work.tb_hqc51_secret_sampler',
                     *plusargs,'-do','run -all; quit -f','-l',log)
            result=log.read_text(errors='replace')
            if (f'SECRET SAMPLER PASS limb={limb} cases=132 ' not in result or
                    f'gapped={gapped}' not in result or '# Errors: 0,' not in result):
                raise SystemExit(f'Sampler regression failed. See {log}.')

if __name__ == '__main__':
    main()
