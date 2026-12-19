"""Check the scaled forward RS recurrence against the archived C outputs.

The Python datapath builds its arithmetic from 0x11b, not the C headers.
The headers are read only for exhaustive checks of the reference constants.
Run with python3 -B scale.py. A compiler is used only by --corners-c.
"""
import argparse
from collections import Counter
from hashlib import sha256
from pathlib import Path
import re

HERE=Path(__file__).resolve().parent
REF=(HERE/'../../../../../../../latest/c_ref/model_v51').resolve()
PARAMS={1:(46,16,15),3:(56,24,16),5:(90,32,29)}
VECTORS_SHA256='63a7065898ccaccb426769ab5e4fdb118ccc61c4a80251f65a96a6deb09b17df'


def need(ok,message):
    if not ok:
        raise ValueError(message)


def polynomial_product(a,b):
    result=0
    for _ in range(8):
        if b&1:
            result^=a
        a=(a<<1)^(0x11b if a&128 else 0)
        b>>=1
    return result


MUL=[bytes(polynomial_product(a,b) for b in range(256)) for a in range(256)]
EXP=[1]
for _ in range(254):
    EXP.append(MUL[3][EXP[-1]])
need(len(set(EXP))==255 and MUL[3][EXP[-1]]==1,'primitive element')
LOG=[0]*256
for index,element in enumerate(EXP):
    LOG[element]=index
INV=[0]+[EXP[-LOG[x]%255] for x in range(1,256)]


def alpha(exponent):
    return EXP[exponent%255]


def table(header,name):
    match=re.search(r'\b'+name+r'(?:\[[^]]+\])+\s*=\s*\{(.*?)\}\s*;',header,re.S)
    need(match is not None,name)
    text=re.sub(r'/\*.*?\*/|//[^\n]*','',match.group(1),flags=re.S)
    return [int(tok,0) for tok in re.findall(r'0[xX][0-9a-fA-F]+|\d+',text)]


def verify_headers():
    source=REF/'src/ref'
    manifest=REF.parent/'hqc51_sha256.txt'
    digests={name:digest for digest,name in (s.split(maxsplit=1) for s in manifest.read_text().splitlines())}
    def read(name):
        path=source/name
        data=path.read_bytes()
        need(sha256(data).hexdigest()==digests[path.relative_to(REF).as_posix()],name)
        return data.decode()
    common=read('gf.h')
    need(re.search(r'gf_alpha\s*=\s*0x03\s*;',common),'gf_alpha')
    need(table(common,'gf_exp')==EXP+EXP[:3],'gf_exp')
    need(table(common,'gf_log')==LOG,'gf_log')
    print('GF tables 258 + 256 entries')
    count=0
    for level,(n,k,t) in PARAMS.items():
        header=read(f'hqc-{level}/reed_solomon.h')
        params=read(f'hqc-{level}/parameters.h')
        for field,expected in [('PARAM_N1',n),('PARAM_K',k),('PARAM_T',t),('PARAM_GF_POLY',0x11b)]:
            need(int(re.search(r'#define\s+'+field+r'\s+(\w+)',params).group(1),0)==expected,field)
        synd=table(header,'alpha_ij_pow')
        points=table(header,'eval_alpha_pow')
        need(synd==[alpha((i+1)*j) for i in range(2*t) for j in range(1,n)],(level,'alpha_ij_pow'))
        need(points==[alpha(-(n-k+j)*i) for j in range(k) for i in range(1,t+1)],(level,'eval_alpha_pow'))
        count+=len(synd)+len(points)
        print(f'HQC-{level} alpha_ij_pow {len(synd)}, eval_alpha_pow {len(points)}')
    return count


def syndromes(word,t):
    # The reference uses c[0] as the coefficient of x^0.
    direct=[]
    for power in range(1,2*t+1):
        value=0
        for j,c in enumerate(word):
            value^=MUL[c][alpha(power*j)]
        direct.append(value)
    # Consume the received stream in its natural order, one symbol per step.
    scaled=[0]*(2*t)
    taps=[MUL[alpha(-i-1)] for i in range(2*t)]
    for c in word:
        for i in range(2*t):
            scaled[i]=taps[i][scaled[i]]^c
    return direct,scaled


def berlekamp_massey(S,t):
    """Yield each pre-update state, then the final state. Preserve the C cap t."""
    sigma=[1]+[0]*t
    history=[0,1]+[0]*(t-1)
    degree=prior_degree=0
    rho=-1
    prior_d=1
    for mu in range(2*t):
        discrepancy=S[mu]
        for i in range(1,min(t,mu)+1):
            discrepancy^=MUL[sigma[i]][S[mu-i]]
        next_degree=mu-rho+prior_degree
        promote=discrepancy!=0 and next_degree>degree
        yield (degree,prior_degree,rho,promote),sigma,history,discrepancy,prior_d
        need(prior_d!=0,'nonzero historical discrepancy')
        ratio=MUL[discrepancy][INV[prior_d]]
        saved=sigma
        sigma=[c^MUL[ratio][h] for c,h in zip(saved,history)]
        if promote:
            degree,prior_degree=next_degree,degree
            rho,prior_d=mu,discrepancy
            history=[0]+saved[:-1]
        else:
            history=[0]+history[:-1]
    yield (degree,prior_degree,rho,False),sigma,history,0,prior_d


def polynomials(S,sigma,t):
    # Z = sigma * (1 + S[0] x + S[1] x^2 + ...) modulo x^(t+1).
    z=sigma.copy()
    for i in range(1,t+1):
        for j in range(i):
            z[i]^=MUL[sigma[j]][S[i-1-j]]
    # The v5.1 denominator is x * sigma'(x). Keep the odd exponents intact.
    odd=[c if i&1 else 0 for i,c in enumerate(sigma)]
    return sigma,z,odd


def evaluate(coefficients,x):
    value=0
    for coefficient in reversed(coefficients):
        value=MUL[value][x]^coefficient
    return value


def compare(S,F,n,k,t,tail,counts):
    """Run both syndrome conventions independently. Check the scaling invariant."""
    def scale(coefficients,offset=0):
        return [MUL[c][alpha(-(n-1)*(i+offset))] for i,c in enumerate(coefficients)]
    need(scale(S,1)==F,'forward syndrome')
    direct=list(berlekamp_massey(S,t))
    forward=list(berlekamp_massey(F,t))
    need(len(direct)==len(forward)==2*t+1,'BM length')
    for mu,(left,right) in enumerate(zip(direct,forward)):
        control,sigma,h,d,prior=left
        other,sigma_f,h_f,d_f,prior_f=right
        degree,_,rho,promote=control
        need(control==other,(mu,'BM control'))
        need(scale(sigma)==sigma_f,(mu,'sigma'))
        need(scale(h,rho-mu)==h_f,(mu,'shifted history'))
        need(scale([prior],rho+1)==[prior_f],(mu,'historical discrepancy'))
        if mu<2*t:
            need(scale([d],mu+1)==[d_f],(mu,'discrepancy'))
            counts['rounds']+=1
            counts['promotions']+=int(promote)
        counts['oversized_degree']+=int(degree>t)
    normal=polynomials(S,sigma,t)
    shifted=polynomials(F,sigma_f,t)
    for a,b in zip(normal,shifted):
        need(scale(a)==b,'polynomial coefficients')
    output=bytearray(tail)
    for j in range(k):
        raw=alpha(-(n-k+j))
        new=alpha(k-1-j)
        need(MUL[new][alpha(-(n-1))]==raw,'message position')
        values=tuple(evaluate(poly,new) for poly in shifted)
        need(values==tuple(evaluate(poly,raw) for poly in normal),'message evaluation')
        locator,numerator,denominator=values
        counts['evaluations']+=1
        if locator==0 and denominator!=0:
            output[j]^=MUL[numerator][INV[denominator]]
            counts['corrections']+=1
        if locator==0 and denominator==0:
            counts['singular_roots']+=1
    return bytes(output)


def realize_syndromes(S,n,k,t):
    """Solve for the parity symbols of a received word with a chosen syndrome."""
    need(n-k==2*t,'square parity system')
    # The first 2t columns are Vandermonde columns with distinct nonzero points.
    tail=bytes(range(1,k+1))
    rows=[]
    for i,target in enumerate(S,1):
        for j,c in enumerate(tail,n-k):
            target^=MUL[c][alpha(i*j)]
        rows.append([alpha(i*j) for j in range(2*t)]+[target])
    for col in range(2*t):
        pivot=next(r for r in range(col,2*t) if rows[r][col])
        rows[col],rows[pivot]=rows[pivot],rows[col]
        factor=MUL[INV[rows[col][col]]]
        rows[col]=[factor[c] for c in rows[col]]
        for r in range(2*t):
            if r!=col:
                product=MUL[rows[r][col]]
                rows[r]=[x^product[y] for x,y in zip(rows[r],rows[col])]
    return bytes(row[-1] for row in rows)+tail


def corner_words(n,k,t):
    """Extra words outside the 576 archived vectors, for two rare BM branches."""
    for F in ([0,1]*t,[0]*(2*t-1)+[1]):
        S=[MUL[v][alpha((n-1)*(i+1))] for i,v in enumerate(F)]
        word=realize_syndromes(S,n,k,t)
        need(syndromes(word,t)==(S,F),'synthesized input')
        stats=Counter()
        expected=compare(S,F,n,k,t,word[n-k:],stats)
        need(expected==word[n-k:],'corner output')
        if F[1]:
            need(stats['singular_roots']==1,'multiple root at final message position')
        else:
            need(stats['oversized_degree']==1,'degree 2t at the final update')
        yield word,expected


def print_reference_corners():
    """Optional C cross-check for the six extra words, in vectors.txt format."""
    import tempfile
    from ctypes import create_string_buffer
    from vectors import library
    manifest=REF.parent/'hqc51_sha256.txt'
    for line in manifest.read_text().splitlines():
        digest,name=line.split(maxsplit=1)
        need(sha256((REF/name).read_bytes()).hexdigest()==digest,('C manifest',name))
    with tempfile.TemporaryDirectory(dir=HERE) as tmp:
        for level,(n,k,t) in PARAMS.items():
            lib=library(level,tmp)
            for word,expected in corner_words(n,k,t):
                output=create_string_buffer(k)
                lib.reed_solomon_decode(output,create_string_buffer(word,(n+7)//8*8))
                need(output.raw==expected,('C corner output',level))
                print(level,word.hex(),output.raw.hex())


def main():
    cli=argparse.ArgumentParser()
    cli.add_argument('--vectors-only',action='store_true',help='skip the original C header checks')
    cli.add_argument('--corners-c',action='store_true',help='print the six extra C-checked words only')
    opt=cli.parse_args()
    if opt.corners_c:
        print_reference_corners()
        return
    if not opt.vectors_only:
        print('RS alpha entries',verify_headers())
    data=(HERE/'vectors.txt').read_bytes()
    need(sha256(data).hexdigest()==VECTORS_SHA256,'archived C vectors')
    stats={level:Counter() for level in PARAMS}
    for line,row in enumerate(data.decode().splitlines(),1):
        label,received,expected=row.split()
        level=int(label)
        n,k,t=PARAMS[level]
        word=bytes.fromhex(received)
        need(len(word)==n and len(expected)==2*k,'field lengths')
        reference,forward=syndromes(word,t)
        message=compare(reference,forward,n,k,t,word[n-k:],stats[level])
        need(message.hex()==expected,('C output',line))
        stats[level]['vectors']+=1
    extras=[]
    for level,counts in stats.items():
        n,k,t=PARAMS[level]
        need(counts['vectors']==192 and counts['rounds']==192*2*t,'vector coverage')
        for word,message in corner_words(n,k,t):
            extras.append(f'{level} {word.hex()} {message.hex()}\n')
        print(f'HQC-{level}',dict(counts))
    need(len(extras)==6,'corner count')
    extra_path=HERE/'corners.txt'
    if extra_path.exists():
        need(extra_path.read_bytes()==''.join(extras).encode('ascii'),'extra C corner archive')
    print('PASS 576 C vectors and 6 synthetic syndrome tests')


if __name__=='__main__':
    main()
