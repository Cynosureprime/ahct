#!/bin/sh
# make-emoji.sh -- emoji example (chapter "Word generation"): invented passwords only.
# top.txt      50 popular emoji, one per line, in the form a phone keyboard sends (U+FE0F where it adds one).
# target.hash  1,100 MD5 hashes:
#   300 word + emoji, 200 word + 1-3 digits + emoji, 150 emoji + word, 100 Capitalised word + emoji,
#   100 word + the same emoji two or three times, 100 word + one older symbol from U+2600-U+267F
#   (hearts, suits, smileys, stars, notes, no U+FE0F), 150 three or four emoji from U+1F600-U+1F64F alone.
#   Emoji are 85% from top.txt and 15% from others; a third of those that take U+FE0F are typed
#   without it; hand emoji carry a skin tone a third of the time, and the facepalm and shrug
#   sometimes a gender (a ZWJ sequence).
# truth.txt    category:password, for checking, not for the reader.
D=.
python3 - "$D/words.dic" <<'PY'
import random, hashlib, sys
r = random.Random(128512)
words = [w.strip() for w in open(sys.argv[1]) if w.strip() and w.strip().isalpha()]
top = ('😂 ❤️ 🤣 👍 😭 🙏 😘 🥰 😍 😊 🎉 😁 💕 🥺 😅 🔥 ☺️ 🤦 ♥️ 🤷 🙄 😆 🤗 😉 🎂 '
       '🤔 👏 🙂 😳 🥳 😎 👌 💜 😔 💪 ✨ 💖 👀 😋 😏 😢 👉 💗 😩 💯 🌹 💞 🎈 💙 😃').split()
assert len(top) == 50
other = '🍕 🐶 🌸 ⚽ 🎮 🍀 ☕ 🌈 🦄 💀 🐱 🍓 🌙 🎵 🚀 🍺 🌻 🐼 💎 ⭐'.split()
symbols = '♡ ☺ ♠ ♣ ☻ ♥ ★ ☆ ♪ ♫ ☀ ☁ ☂ ☯'.split()
hands = set('👍 🙏 👏 💪 👌 👉 🤦 🤷'.split())
tones = [chr(c) for c in range(0x1F3FB, 0x1F400)]
def emoji():
    e = r.choices(top, weights=[1 / (i + 1) for i in range(50)])[0] if r.random() < 0.85 else r.choice(other)
    if e.endswith('️') and r.random() < 1 / 3: e = e[:-1]
    if e in hands:
        if r.random() < 1 / 3: e += r.choice(tones)
        if e[0] in '🤦🤷' and r.random() < 0.6: e += '‍' + r.choice('♀♂') + '️'
    return e
def word(): return r.choice(words)
seen = set(); out = []
def add(cat, p):
    if p in seen: return False
    seen.add(p); out.append((cat, p)); return True
plan = [('word+emoji', 300, lambda: word() + emoji()),
        ('word+digits+emoji', 200, lambda: word() + str(r.randrange(10 ** r.randint(1, 3))) + emoji()),
        ('emoji+word', 150, lambda: emoji() + word()),
        ('Word+emoji', 100, lambda: word().capitalize() + emoji()),
        ('word+repeat', 100, lambda: (lambda e: word() + e * r.randint(2, 3))(emoji())),
        ('word+symbol', 100, lambda: word() + r.choice(symbols)),
        ('emoji-only', 150, lambda: ''.join(chr(r.randrange(0x1F600, 0x1F650)) for _ in range(r.randint(3, 4))))]
for cat, n, f in plan:
    k = 0
    while k < n: k += add(cat, f())
r.shuffle(out)
open('target.hash', 'w').write(''.join(hashlib.md5(p.encode()).hexdigest() + '\n' for c, p in out))
open('truth.txt', 'w').write(''.join(c + ':' + p + '\n' for c, p in out))
open('top.txt', 'w').write('\n'.join(top) + '\n')
PY
