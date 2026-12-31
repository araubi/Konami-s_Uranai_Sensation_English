# Project paths and reading of the user's original disk
import os, sys, hashlib
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORIG_SHA1='f9499b9797c3bfe57623d5f82b578eb04787b364'
ORIG=os.environ.get('URANAI_ORIG',os.path.join(ROOT,'orig.dsk'))
# alternative dump "(ja)": the same except for the list of people (sectors 59Eh-59Fh filled with E5h, no data)
ALT_SHA1='ed476ec5e77b39a2d9ba4df3b5eca50938131a48'
ALT=os.environ.get('URANAI_ALT',os.path.join(ROOT,'orig_alt.dsk'))
SJ=os.environ.get('SJASMPLUS','sjasmplus')
_orig=None
def orig():
    global _orig
    if _orig is None:
        if not os.path.exists(ORIG):
            sys.exit('%s is missing: copy your image of the original disk there (SHA-1 %s)'%(ORIG,ORIG_SHA1))
        d=open(ORIG,'rb').read()
        if hashlib.sha1(d).hexdigest()!=ORIG_SHA1:
            sys.exit('%s is not the expected disk (SHA-1 %s)'%(ORIG,ORIG_SHA1))
        _orig=d
    return _orig
def alt():
    if not os.path.exists(ALT):
        sys.exit('%s is missing: copy your image of the alternative dump there (SHA-1 %s)'%(ALT,ALT_SHA1))
    d=open(ALT,'rb').read()
    if hashlib.sha1(d).hexdigest()!=ALT_SHA1:
        sys.exit('%s is not the expected disk (SHA-1 %s)'%(ALT,ALT_SHA1))
    return d
