#!/bin/sh
# make-newtype.sh -- "Discovering a hash type" example (chapter "Reduce, Recycle, Reuse"): invented data only.
# nt.found   an NTLM found file, hash:plain, 300 lines: 240 ordinary passwords, and 60 strings a site
#            stored for a password p, base64(rev(base64(p))), that reached a list as plaintexts.
# nt.txt     450 NTLM hashes left unsolved: 150 of base64(rev(base64(p))), 150 of rev(base64(p)),
#            150 of random strings nothing here finds.
# md5.found  an MD5 found file, 240 lines: 200 ordinary, 40 of md5(md5_uc(p) . CR LF) "solved" as
#            plain MD5 with the uppercase inner hex and the line end as the plaintext.
# md5.txt    300 MD5 hashes left: 150 md5(md5_uc(p) . CR LF), 100 md5(md5_uc(p) . LF), 50 random.
# nt.truth, md5.truth  hash:password for every constructed hash (for checking, not the reader).
D=.
python3 - "$D/words.dic" <<'PY'
import random, hashlib, base64, sys, string
r = random.Random(1000)
words = [w.strip() for w in open(sys.argv[1]) if w.strip()]
def ntlm(s): return hashlib.new('md4', s.encode('utf-16le')).hexdigest()
def md5(b): return hashlib.md5(b).hexdigest()
def b64(s): return base64.b64encode(s.encode()).decode()
def R(p): return b64(p)[::-1]
def E(p): return b64(R(p))
def junk(n): return ''.join(r.choice(string.ascii_letters + string.digits) for _ in range(n))
def hx(b): return b.decode() if all(32 < c < 127 and c != 58 for c in b) else '$HEX[' + b.hex() + ']'
pw = r.sample(words, 600)
ord_ = set()
while len(ord_) < 240:
    w = r.choice(words)
    ord_.add(w + (str(r.randrange(100)) if r.random() < 0.5 else ''))
found = [ntlm(p) + ':' + p for p in sorted(ord_)]
found += [ntlm(E(p)) + ':' + E(p) for p in pw[:60]]
r.shuffle(found)
left = [(ntlm(E(p)), p) for p in pw[60:210]] + [(ntlm(R(p)), p) for p in pw[210:360]]
left += [(ntlm(junk(12)), '') for _ in range(150)]
r.shuffle(left)
open('nt.found', 'w').write('\n'.join(found) + '\n')
open('nt.txt', 'w').write(''.join(h + '\n' for h, _ in left))
open('nt.truth', 'w').write(''.join(h + ':' + p + '\n' for h, p in left if p))
q = random.Random(4721)
mw = q.sample(words, 290)
uc = lambda p: md5(p.encode()).upper().encode()
crlf = lambda p: md5(uc(p) + b'\r\n')
lf = lambda p: md5(uc(p) + b'\n')
mord = set()
while len(mord) < 200:
    mord.add(q.choice(words) + str(q.randrange(1000)))
mf = [md5(p.encode()) + ':' + p for p in sorted(mord)]
mf += [crlf(p) + ':' + hx(uc(p) + b'\r\n') for p in mw[:40]]
q.shuffle(mf)
ml = [(crlf(p), p) for p in mw[40:190]] + [(lf(p), p) for p in mw[190:290]]
ml += [(md5(junk(12).encode()), '') for _ in range(50)]
q.shuffle(ml)
open('md5.found', 'w').write('\n'.join(mf) + '\n')
open('md5.txt', 'w').write(''.join(h + '\n' for h, _ in ml))
open('md5.truth', 'w').write(''.join(h + ':' + p + '\n' for h, p in ml if p))
PY
