#!/bin/sh
# make-reuse.sh -- "Reduce, Recycle, Reuse" example (chapter "Word generation"): invented data only.
# site.txt   300 MD5 hashes from one site, md5(password . salt), the salt fixed and unknown to the reader.
# found.txt  an old found file, hash:plain, 790 lines: 200 of the site's hashes "solved" as plain MD5
#            with the salt inside the plaintext, 300 ordinary MD5 solutions of other hashes, 200
#            forum hashes md5(md5(pass).salt) "solved" as plain MD5 with inner hex + salt as the
#            plaintext (150 3-byte salts, 2611; 50 30-byte, 2711), and 90 of those forum users'
#            passwords as ordinary MD5 solutions.
# nest-truth.txt  forum hash:salt:password, salt in $HEX[] when it holds a colon (for checking).
# ru.txt     71 Russian words, UTF-8, a wordlist the reader has.
# truth.txt  hash, then the true password in $HEX[] when it is not ASCII (for test.sh, not the reader).
D=.
python3 - "$D/words.dic" <<'PY'
import random, hashlib, sys
r = random.Random(2412)
salt = b'583920QWEqwe_+)(_+)(*-581920x;vbn;zxcvbnqwE:RTYUi58392kjhgf;3w8475tyhgb'
assert len(salt) == 71
words = [w.strip() for w in open(sys.argv[1]) if w.strip()]
ru = ('пароль привет солнце кошка собака весна зима лето осень москва музыка машина дорога '
      'футбол марина наташа сергей андрей ольга светлана максим любовь звезда облако море '
      'река город школа работа деньги счастье мечта ангел дракон тигр волк медведь лиса '
      'заяц рыба птица цветок роза ромашка яблоко вишня малина шоколад конфета молоко хлеб '
      'чай кофе книга песня кино театр парк сад дом окно дверь стол небо луна земля огонь '
      'вода ветер гроза радуга').split()
assert len(ru) == 71, len(ru)
lat = "qwertyuiop[]asdfghjkl;'zxcvbnm,."
cyr = 'йцукенгшщзхъфывапролджэячсмитьбю'
onlat = str.maketrans(cyr, lat)
def hx(b): return b.decode() if all(32 < c < 127 and c != 58 for c in b) else '$HEX[' + b.hex() + ']'
seen = set(); pw = []
def add(p):
    if p not in seen: seen.add(p); pw.append(p)
while len(pw) < 110: n = r.randint(4, 8); add(str(r.randrange(10 ** (n - 1), 10 ** n)).encode())
while len(pw) < 210: add(r.choice(words).encode())
while len(pw) < 250: add((r.choice(words) + str(r.randrange(10 ** r.randint(1, 4)))).encode())
while len(pw) < 280: add(r.choice(ru).translate(onlat).encode())
while len(pw) < 300:
    w = r.choice(ru)
    if r.random() < 0.3: w += str(r.randrange(1980, 2013))
    add(w.encode('cp1251'))
r.shuffle(pw)
H = [hashlib.md5(p + salt).hexdigest() for p in pw]
open('site.txt', 'w').write(''.join(h + '\n' for h in H))
open('truth.txt', 'w').write(''.join(h + ':' + hx(p) + '\n' for h, p in zip(H, pw)))
open('ru.txt', 'w').write('\n'.join(ru) + '\n')
found = [h + ':' + hx(p + salt) for h, p in zip(H[:200], pw[:200])]
other = set()
while len(other) < 300:
    other.add(r.choice(words) + (str(r.randrange(100)) if r.random() < 0.6 else ''))
found += [hashlib.md5(p.encode()).hexdigest() + ':' + p for p in sorted(other)]
r.shuffle(found)
# Forum hashes, md5(md5(pass) . salt), "solved" as plain MD5 with the inner hex and the salt as the
# plaintext: 150 with the 3-byte salt of the older forum software (hashcat 2611), 50 with the 30-byte
# salt of the newer (2711).  Salt bytes are 33-126.  For 90 of them the found file also holds the
# person's password as an ordinary MD5 solution from somewhere else.
q = random.Random(2611)
npw = []
while len(npw) < 200:
    w = q.choice(words)
    p = (w if len(npw) < 80 else w + str(q.randrange(10 ** q.randint(1, 4)))).encode()
    if p not in seen and p not in npw: npw.append(p)
q.shuffle(npw)
nest, ntruth = [], []
for i, p in enumerate(npw):
    s = bytes(q.randint(33, 126) for _ in range(3 if i < 150 else 30))
    inner = hashlib.md5(p).hexdigest().encode()
    h = hashlib.md5(inner + s).hexdigest()
    nest.append(h + ':' + hx(inner + s))
    ntruth.append(h + ':' + hx(s) + ':' + p.decode())
    if i % 20 < 9: nest.append(inner.decode() + ':' + p.decode())
for l in nest: found.insert(q.randrange(len(found) + 1), l)
open('found.txt', 'w').write('\n'.join(found) + '\n')
open('nest-truth.txt', 'w').write('\n'.join(ntruth) + '\n')
PY
