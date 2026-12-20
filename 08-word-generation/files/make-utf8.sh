#!/bin/sh
# make-utf8.sh -- pcfg UTF-8 example (section "Word generation"): invented passwords in six scripts.
# utrain.txt is 12,000 solved passwords; utarget.txt / utarget.hash are 3,000 others (MD5).
python3 - <<'PY'
import random, hashlib
r = random.Random(7501)
V = {
 'de': 'straße schön müller grün bär käse fußball mädchen schlüssel glück löwe süß'.split(),
 'pl': 'zażółć gęś jaźń łódź wiśnia żaba świat pięść mąż gołąb książka róża'.split(),
 'ru': 'привет ёжик щука хлеб кошка солнце вишня яблоко москва счастье мечта звезда'.split(),
 'el': 'κωδικός ελλάδα θάλασσα ήλιος αγάπη φίλος σπίτι νερό ουρανός'.split(),
 'tr': 'ışık kızım yıldız sıcak ılık kırmızı aşkım güneş çiçek'.split(),
 'en': 'monkey dragon sunshine master shadow summer'.split(),
}
words = [w for l in V.values() for w in l]
def z(lst): return lst[min(int(r.paretovariate(1.1)) - 1, len(lst) - 1)]
def one():
    w = z(words) if r.random() < 0.5 else r.choice(words)
    if r.random() < 0.35: w = w[0].upper() + w[1:]
    x = r.random()
    if x < 0.45: return w + '%02d' % r.randrange(100)
    if x < 0.80: return w + str(r.randrange(1960, 2013))
    if x < 0.90: return w + '!'
    return w
seen = set(); pw = []
while len(pw) < 15000:
    p = one()
    if p not in seen: seen.add(p); pw.append(p)
r.shuffle(pw)
open('utrain.txt', 'w').write('\n'.join(pw[:12000]) + '\n')
open('utarget.txt', 'w').write('\n'.join(pw[12000:]) + '\n')
open('utarget.hash', 'w').write(''.join(hashlib.md5(p.encode()).hexdigest() + '\n' for p in pw[12000:]))
PY
