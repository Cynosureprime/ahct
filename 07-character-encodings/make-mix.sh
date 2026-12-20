#!/bin/sh
# make-mix.sh -- wlclass example: an invented mixed wordlist, mix.txt, and its parts.
python3 - "${1:-words.dic}" <<'PY'
import sys, random, hashlib, base64
r = random.Random(611)
ascii_w = [l.strip() for l in open(sys.argv[1]) if l.strip()]
V = {
 'de': 'straße schön müller grün bär käse fußball mädchen schlüssel würstchen glück hölle töchter über größe weiß kühl löwe süß gemütlich'.split(),
 'pl': 'zażółć gęślą jaźń łódź źrebię wiśnia żaba świat pięść ćma mąż gołąb dziękuję książka pszczoła źdźbło łabędź róża'.split(),
 'uk': 'привіт їжак ґанок хліб кіт сонце вишня яблуко київ щастя мрія любов пісня зірка ґудзик їжа євро україна дякую'.split(),
 'ru': 'привет ёжик щука хлеб кошка солнце вишня яблоко москва счастье мечта любовь песня звезда спасибо россия'.split(),
 'el': 'κωδικός ελλάδα θάλασσα ήλιος αγάπη φίλος σπίτι νερό καλημέρα ουρανός'.split(),
 'ja': 'さくら ねこ とうきょう パスワード 東京 愛 ひまわり サッカー'.split(),
}
def num(w): return w + ('%02d' % r.randrange(100) if r.random() < 0.6 else '')
out = []
out += [num(r.choice(ascii_w)).encode() for _ in range(1000)]
for lang, n in (('de', 60), ('pl', 120), ('uk', 80), ('ru', 80), ('el', 40), ('ja', 20)):
    out += [num(r.choice(V[lang])).encode() for _ in range(n)]
out += [num(r.choice(V['uk'] + V['ru'])).encode('cp1251') for _ in range(100)]
out += [num(r.choice(V['de'])).encode('cp1252') for _ in range(60)]
for _ in range(40):
    w = r.choice(V['ru'] + V['uk']).encode(); out.append(w.decode('cp1251', 'replace').encode())
for _ in range(20):
    w = r.choice(V['de'] + V['pl']).encode(); out.append(w.decode('cp1252', 'replace').encode())
for _ in range(20):
    out.append(bytes([r.randrange(0x80, 0x100), 0x01, r.randrange(0x80, 0x100)]) + b'x' + bytes([0x7f]))
for _ in range(30): out.append(hashlib.md5(r.choice(ascii_w).encode()).hexdigest().encode())
for _ in range(20): out.append(hashlib.sha1(r.choice(ascii_w).encode()).hexdigest()[:30].encode())
for _ in range(20): out.append(base64.b64encode(hashlib.md5(r.choice(ascii_w).encode()).digest()))
a64 = './0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'
for _ in range(10): out.append(('$1$' + ''.join(r.choice(a64) for _ in range(8)) + '$' + ''.join(r.choice(a64) for _ in range(22))).encode())
for _ in range(10): out.append(b'&#9679;' * r.randrange(6, 12))
for _ in range(10):
    g = list('-'.join(''.join(r.choice('abcdefghijklmnopqrstuvwxyz') for _ in range(6)) for _ in range(3)))
    g[r.choice([5, 7, 12, 14, 19])] = str(r.randrange(10))
    out.append(''.join(g).encode())
for _ in range(20):
    w = (num(r.choice(V['uk'] + V['pl'])) + ':' + str(r.randrange(10))).encode()
    out.append(b'$HEX[' + w.hex().encode() + b']')
out += [b''] * 5
r.shuffle(out)
open('cyr.dic', 'w').write('\n'.join(sorted(set(V['uk'] + V['ru']))) + '\n')
open('de.dic', 'w').write('\n'.join(sorted(V['de'])) + '\n')
open('mix.txt', 'wb').write(b'\n'.join(out) + b'\n')
PY
