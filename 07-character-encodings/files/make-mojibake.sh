#!/bin/sh
# make-mojibake.sh -- "Mojibake" example (chapter "Character encodings"): invented data only.
# mj.words  90 clean words, UTF-8: 45 with accented Latin letters, 45 Russian.  The list the reader has.
# mj.txt    90 MD5 hashes from one site: 30 of the words as typed, 30 Latin words damaged before
#           hashing (UTF-8 read as CP1252, written as UTF-8 again), 30 Russian words damaged the
#           same way through CP1251.
# mj.truth  hash:plaintext the site hashed (for checking, not the reader).
python3 - <<'PY'
import random, hashlib
r = random.Random(1252)
lat = ('straße schön grün bär käse fußball mädchen schlüssel glück löwe süß größe tür küche '
       'brötchen frühling café crème élève été fête forêt château garçon cœur noël hôtel '
       'déjà français mañana niño señor corazón canción jamón año pingüino łódź gęś wiśnia '
       'żaba książka róża çiçek güneş').split()
ru = ('пароль привет солнце кошка собака весна зима лето осень москва музыка машина дорога '
      'футбол марина наташа сергей андрей ольга светлана максим любовь звезда облако море '
      'небо луна река город школа работа деньги счастье мечта ангел дракон тигр волк медведь лиса '
      'заяц рыба птица цветок роза').split()
assert len(lat) == 45 and len(ru) == 45, (len(lat), len(ru))
# Windows' lenient decode: the five bytes CP1252 leaves undefined become the C1 controls.
def cp1252(b): return ''.join(chr(c) if c in (0x81, 0x8d, 0x8f, 0x90, 0x9d) else bytes([c]).decode('cp1252') for c in b)
def cp1251(b): return ''.join(chr(c) if c == 0x98 else bytes([c]).decode('cp1251') for c in b)
r.shuffle(lat); r.shuffle(ru)
site = [w for w in lat[:15] + ru[:15]]
site += [cp1252(w.encode()) for w in lat[15:]]
site += [cp1251(w.encode()) for w in ru[15:]]
r.shuffle(site)
H = [hashlib.md5(p.encode()).hexdigest() for p in site]
words = lat + ru
r.shuffle(words)
open('mj.words', 'w').write('\n'.join(words) + '\n')
open('mj.txt', 'w').write(''.join(h + '\n' for h in H))
open('mj.truth', 'w').write(''.join(h + ':' + p + '\n' for h, p in zip(H, site)))
PY
