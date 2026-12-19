"""Port tests of the three-level cyclic product using an independent integer model."""
from pathlib import Path
import random
import sys

def generate(path, count):
    rng = random.Random(3426)
    with path.open('w') as f:
        for trial in range(count):
            for length, weights in [(17669, (66,67,76)), (35851, (100,101,114)), (57637, (131,132,150))]:
                w = weights[trial%3]
                mask = (1 << length)-1
                words = (length+127)//128
                if trial == 0:
                    edges = {0,1,5,15,16,23,24,735,736,737,767,768,769,
                             length-1,length-2,length-5,length-128,length-736}
                    pos = list(edges) + rng.sample(range(800,length-800),w-len(edges))
                elif trial in (1,2,3):
                    pos = rng.sample(range(trial,length,16),w)
                    pos.sort(reverse=trial==2)
                elif trial in (4,5,6):
                    # Leave all six buckets odd for even weights. Include the 15 -> 0 seam.
                    pos = [(5*j)%16 for j in (0,3,6,9,12,15)][:6-w%2]
                    pos += rng.sample(range(16,length,16), w-len(pos))
                else:
                    pos = rng.sample(range(length),w)
                for repeat in range(2 if trial%3==2 else 1):
                    raw = rng.getrandbits(128*words)
                    x = raw & mask
                    product = 0
                    for p in pos:
                        product ^= (x << p | x >> (length-p)) & mask
                    print(length,w,repeat,int(trial in (1,4,7,8)),file=f)
                    print(*(f'{p:x}' for p in pos),file=f)
                    for _ in range(words):
                        print(f'{raw%2**128:032x} {product%2**128:032x}',file=f)
                        raw >>= 128
                        product >>= 128

if __name__ == '__main__':
    generate(Path('input.txt'), int(sys.argv[1]))
