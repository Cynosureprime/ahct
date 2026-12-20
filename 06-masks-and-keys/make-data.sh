#!/bin/sh
# make-data.sh -- the hash lists of the masks chapter, as MD5, all made from words.dic.
#   hashes.txt  400 passwords: 100 word + two digits, 100 word + a year from 1960 to 2009
#               (one of them twice, so 99 hashes), 100 two digits + word, 100 Capitalized
#               word + two digits + one of five endings
#   place.txt   400 more: 100 each of word sym word, digit word digit, word two digits WORD,
#               and ending word two digits
# Each password has one reading: none is also another word of words.dic with other digits.
python3 - <<'PY'
import hashlib, random
r = random.Random(2350)
md5 = lambda s: hashlib.md5(s.encode()).hexdigest()
ALL = set(l.strip() for l in open('words.dic') if l.strip())
W = sorted(w for w in ALL if w.isalpha())
E = ['!', '!!', '#1', '?', '@work']
seen = set()
def readings(p):
    """the ways p is a word of words.dic with up to four digits before or after it"""
    n = 0
    for k in range(0, 5):
        if k and len(p) > k and p[-k:].isdigit() and p[:-k] in ALL: n += 1
        if k and len(p) > k and p[:k].isdigit() and p[k:] in ALL: n += 1
    return n + (p in ALL)
def one(make, digits=True):
    while True:
        p = make()
        if p not in seen and (not digits or readings(p) == 1):
            seen.add(p)
            return p
d2 = lambda: '%02d' % r.randrange(100)
P = [one(lambda: r.choice(W) + d2()) for _ in range(100)]
Y = [one(lambda: r.choice(W) + str(r.randrange(1960, 2010))) for _ in range(99)]
P += Y + [Y[0]]
P += [one(lambda: d2() + r.choice(W)) for _ in range(100)]
P += [one(lambda: r.choice(W).capitalize() + d2() + r.choice(E), False) for _ in range(100)]
open('hashes.txt', 'w').write(''.join(md5(p) + '\n' for p in P))
S = '!@#$%&*-_+.'
def sym():
    w = r.choice(W); return w + r.choice(S) + w
def upper():
    w = r.choice(W); return w + d2() + w.upper()
Q = [one(sym, False) for _ in range(100)]
Q += [one(lambda: str(r.randrange(10)) + r.choice(W) + str(r.randrange(10)), False) for _ in range(100)]
Q += [one(upper, False) for _ in range(100)]
Q += [one(lambda: r.choice(E) + r.choice(W) + d2(), False) for _ in range(100)]
open('place.txt', 'w').write(''.join(md5(p) + '\n' for p in Q))
PY
