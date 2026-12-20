#!/bin/sh
# make-data.sh -- the inputs of the bertillon chapter, all invented from words.dic.
set -e
python3 - <<'PY'
import hashlib, random
r = random.Random(1916)
md5 = lambda s: hashlib.md5(s.encode()).hexdigest()
sha1 = lambda s: hashlib.sha1(s.encode()).hexdigest()
W = [l.strip() for l in open('words.dic') if l.strip()]
A = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
def w(name, lines):
    open(name, 'w').write(''.join(l + '\n' for l in lines))
# salted.txt: 1,000 md5(md5(pass).salt) hashes, three-character salts
def salt(): return ''.join(r.choice(A) for _ in range(3))
w('salted.txt', ['%s:%s' % (md5(md5(p) + s), s) for p in W for s in [salt()]])
# collision.txt: one SHA1 pair that more than one type verifies
w('collision.txt', ['459c5c282e5e6c017f20cbdcc488b507c100bbaa:0000009611'])
# gate.txt: two true pairs, one of them bcrypt cost 12, and three wrong passwords
w('gate.txt', ['%s:ox5:000015' % md5(md5('000015') + 'ox5'),
               '$2a$12$3xrp7EKdP0ggzfNg32UA2.nZjaC84YvQbcNBvT6/lC04oOimp8rSm:!!!!!!!!!',
               '%s:passwrd' % md5('password'), '%s:monkey' % sha1('monika'),
               '%s:x7Q:password' % md5(md5('password') + 'x7q')])
# mixed.txt: 220 MD5, 100 SHA1, 50 md5:salt, and 5 MD5 cut to 31 characters
m = [md5(r.choice(W) + str(i)) for i in range(275)]
L = m[:220] + [sha1(r.choice(W) + str(i)) for i in range(100)] + \
    ['%s:%s' % (h, salt()) for h in m[220:270]] + [h[:31] for h in m[270:275]]
r.shuffle(L)
w('mixed.txt', L)
# sitewide.txt: 100 records that all carry the one salt of the site
S = 'xKq7%$tR_2026_siteWide!'
w('sitewide.txt', ['%s:%s' % (md5(r.choice(W) + S), S) for _ in range(100)])
PY
