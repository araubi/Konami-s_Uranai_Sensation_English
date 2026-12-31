# Makes the IPS patch (orig.dsk -> uranai_en.dsk) and checks that it gives the same disk.
# With --alt it starts from the alternative dump (orig_alt.dsk) and gives the same uranai_en.dsk.
import os, sys, hashlib
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import paths
A=paths.ROOT
args=[x for x in sys.argv[1:] if x!='--alt']; ALT='--alt' in sys.argv
a=paths.alt() if ALT else paths.orig(); b=open(os.path.join(A,'uranai_en.dsk'),'rb').read()
assert len(a)==len(b)
dif=lambda k: a[k]!=b[k]
out=bytearray(b'PATCH'); i=0
while i<len(b):
    if not dif(i): i+=1; continue
    j=i
    while j<len(b) and j-i<0xffff and any(dif(k) for k in range(j,min(j+6,len(b)))): j+=1
    assert i!=0x454F46                      # "EOF" as an offset (it does not occur in 720 KB)
    out+=i.to_bytes(3,'big')+(j-i).to_bytes(2,'big')+b[i:j]; i=j
out+=b'EOF'
r=bytearray(a); k=5
while out[k:k+3]!=b'EOF':
    o=int.from_bytes(out[k:k+3],'big'); n=int.from_bytes(out[k+3:k+5],'big'); r[o:o+n]=out[k+5:k+5+n]; k+=5+n
assert bytes(r)==b
f=os.path.join(A,args[0] if args else ('UranaiSensation_EN_alt.ips' if ALT else 'UranaiSensation_EN.ips'))
open(f,'wb').write(out)
print('IPS',len(out),'bytes, SHA-1',hashlib.sha1(out).hexdigest(),'-> disk',hashlib.sha1(b).hexdigest())
