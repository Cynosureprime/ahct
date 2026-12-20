#!/bin/sh
# make-chasm.sh -- chasm example (section "Word generation"): invented word+ending passwords.
# Writes solved.txt (the passwords already found) and target.hash (MD5 of others, none in solved.txt).
python3 - "${1:-words.dic}" <<'PY'
import sys, random, hashlib
r = random.Random(7101)
words = [l.strip() for l in open(sys.argv[1]) if l.strip()]
r.shuffle(words); words = words[:300]
ends = ['1','12','123','1234','!','01','07','69','99','2008','2009','2010','1987','1990','x','007','11','22','13','!!']
ends += ['%02d' % n for n in range(100)][::7]
def zipf(lst):
    return lst[min(int(r.paretovariate(1.0)) - 1, len(lst) - 1)]
seen = set(); pw = []
while len(pw) < 6000:
    p = zipf(words) + zipf(ends) if r.random() < 0.5 else r.choice(words) + r.choice(ends)
    if p not in seen: seen.add(p); pw.append(p)
solved, target = pw[:3000], pw[3000:]
open('solved.txt', 'w').write('\n'.join(solved) + '\n')
open('target.hash', 'w').write('\n'.join(hashlib.md5(p.encode()).hexdigest() for p in target) + '\n')
PY
