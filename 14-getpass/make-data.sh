#!/bin/sh
# make-data.sh -- the inputs of the getpass chapter: two invented lists, each with its source
# (.orig), its unsolved hashes (.txt) and its solutions as mdsplit files them.
set -e
python3 - <<'PY'
import hashlib, os
md5 = lambda s: hashlib.md5(s.encode()).hexdigest()
sha1 = lambda s: hashlib.sha1(s.encode()).hexdigest()
def w(p, lines):
    os.makedirs(os.path.dirname(p) or '.', exist_ok=True)
    open(p, 'w').write(''.join(l + '\n' for l in lines))
w('bb3/site.orig', [md5('password'), md5('sugar:42'), sha1('turtle1'), md5('Xq7!vR2#mw')])
w('bb3/site.txt', [md5('Xq7!vR2#mw')])
w('bb3/site.MD5x01', [md5('password') + ':password', md5('sugar:42') + ':$HEX[' + b'sugar:42'.hex() + ']'])
w('bb3/site.SHA1x01', [sha1('turtle1') + ':turtle1'])
w('legacy/old.orig', [md5('lasvegas'), md5(md5('monika')), md5('k9#Lp2!qZ')])
w('legacy/old.txt', [md5('k9#Lp2!qZ')])
w('legacy/old.MD5x01', [md5('lasvegas') + ':lasvegas'])
w('legacy/old.MD5x02', [md5(md5('monika')) + ':monika'])
w('s.MD5SALTx01', [md5(md5('password01') + 'K&t') + ':K&t:password01'])
PY
