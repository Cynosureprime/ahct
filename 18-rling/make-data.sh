#!/bin/sh
# make-data.sh -- write the input files of the rling chapter into the current directory.
# All invented, from the book's words.dic (copied in by test.sh).  Deterministic.
set -e
python3 - <<'PY'
import hashlib
W = [w.rstrip('\n') for w in open('words.dic', encoding='utf-8')]
# The two sites share 200 words, and site B repeats one of its own: 201 duplicates.
# lasvegas, line 501, is left out of both (it is a new password below).
W[500] = 'vegas2000'
def save(name, lines):
    with open(name, 'w', encoding='utf-8') as f:
        f.write(''.join(l + '\n' for l in lines))
save('siteA.dic', W[:600])
save('siteB.dic', W[400:] + [W[999]])
save('tried.dic', W[600:900])
# the running list, and a list whose solutions (list.MD5x01) it already holds
save('found.dic', ['password', 'monika', 'turtle1', 'method19', 'blue42'])
md = {p: hashlib.md5(p.encode()).hexdigest() for p in ('password', 'monika')}
save('list.txt', list(md.values()))
save('list.MD5x01', ['%s:%s' % (h, p) for p, h in md.items()])
save('new.pass', ['sugar42', 'lasvegas', 'method19', 'password', 'lasvegas'])
# Two runs against the same 374 hashes: words.dic solves 334, and a new list that holds most
# of the same words in the opposite order solves 327, 10 the first did not and 17 fewer.
D = [w.rstrip('\n') for w in open('words.dic', encoding='utf-8')]
md5 = lambda p: hashlib.md5(p.encode()).hexdigest()
inlist = D[:334]
extra = ['%s%d' % (w, 7) for w in D[334:374]]          # 40 passwords words.dic lacks
plain = inlist + extra
save('hashes.txt', [md5(p) for p in plain])
newlist = list(reversed(D[17:])) + extra[:10]       # the new list drops 17 words, adds 10
old = [p for p in D if p in set(plain)]
new = [p for p in newlist if p in set(plain)]
save('old.res', ['MD5x01 %s:%s' % (md5(p), p) for p in old])
save('new.res', ['MD5x01 %s:%s' % (md5(p), p) for p in new])
save('found.txt', ['%s:%s' % (md5(p), p) for p in old])
# solved.pass: 1,510 solved passwords, with monika, password and turtle1 four times each
sp = ['monika'] * 4 + ['password'] * 4 + ['turtle1'] * 4 + ['111111'] * 2
rest = [w for w in D if w not in ('monika', 'password', 'turtle1', '111111')]
sp += rest + [w + '!' for w in rest[:1510 - len(sp) - len(rest)]]
save('solved.pass', sp)
# the symbolic link, and the two lists of the last figure
import os
os.makedirs('lists', exist_ok=True)
save('lists/master.dic', W)
os.symlink('lists/master.dic', 'current.dic')
save('new.dic', D[:800])
save('old.dic', D[500:])
PY
