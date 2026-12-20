#!/bin/sh
# make-pcfg.sh -- pcfg example (section "Word generation"): an invented site's passwords.
# train.txt is 20,000 passwords already solved; target.hash is the MD5 of 5,000 others.
python3 - "${1:-words.dic}" <<'PY'
import sys, random, hashlib
r = random.Random(7401)
words = [l.strip() for l in open(sys.argv[1]) if l.strip().isalpha()]
names = ('anna ben carla david emma frank grace henry irene jack kate leo maria nick olga peter rosa '
         'sam tina victor wendy alex bella chris diana eric fiona george helen ivan julia').split()
walks = ['qwerty', 'asdfgh', '1qaz2wsx', 'qazwsx', 'zxcvbn', '123qwe', 'qwertyuiop', '1q2w3e4r', 'asdf1234']
leet = str.maketrans('aeios', '43105')
def z(lst, a=1.1): return lst[min(int(r.paretovariate(a)) - 1, len(lst) - 1)]
def year(): return str(r.choice(range(1960, 2013)))
def dd(): return '%02d' % r.randrange(100)
def date(): return '%02d%02d%s' % (r.randint(1, 28), r.randint(1, 12), year())
shapes = [
 (30, lambda: z(words) + dd()),
 (15, lambda: z(words) + year()),
 (10, lambda: z(words).capitalize() + year()),
 (8,  lambda: z(names) + z(['1', '12', '123', '1234', '!', '01'])),
 (8,  lambda: z(words) + z(words)),
 (6,  lambda: z(walks)),
 (6,  lambda: date()),
 (5,  lambda: z(words).translate(leet) + z(['', '1', '!', '123'])),
 (5,  lambda: z(names).capitalize() + '!' + dd()),
 (7,  lambda: z(words)),
]
tot = sum(w for w, _ in shapes)
def one():
    x = r.uniform(0, tot)
    for w, f in shapes:
        x -= w
        if x <= 0: return f()
    return shapes[-1][1]()
seen = set(); pw = []
while len(pw) < 25000:
    p = one()
    if p not in seen: seen.add(p); pw.append(p)
r.shuffle(pw)
open('train.txt', 'w').write('\n'.join(pw[:20000]) + '\n')
open('target.txt', 'w').write('\n'.join(pw[20000:]) + '\n')
open('target.hash', 'w').write(''.join(hashlib.md5(p.encode()).hexdigest() + '\n' for p in pw[20000:]))
PY
