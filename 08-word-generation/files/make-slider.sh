#!/bin/sh
# make-slider.sh -- slider/uSlider example (section "Word generation"): two invented texts and
# passwords cut from them.  page.txt is English, greek.txt is Greek; en.hash and el.hash are MD5.
python3 - <<'PY'
import random, hashlib
r = random.Random(7201)
en = """The Harbour Lane Rowing Club meets every Saturday at half past six, whatever the weather.
New members should bring a towel, a spare pair of socks and a sense of humour.
Our boathouse was built in 1923 and the roof still leaks over the second rack.
The annual regatta is on the first Sunday in June; last year the green boat won by a length.
Please do not feed the swans near the slipway, they are bigger than they look."""
el = """Η ομάδα κωπηλασίας συναντιέται κάθε Σάββατο στις έξι και μισή, ό,τι καιρό κι αν κάνει.
Τα νέα μέλη φέρνουν μια πετσέτα, ένα ζευγάρι κάλτσες και πολύ καλή διάθεση.
Η λέμβος μας χτίστηκε το 1923 και η στέγη ακόμη στάζει πάνω από το δεύτερο ράφι.
Μην ταΐζετε τους κύκνους κοντά στη ράμπα, είναι μεγαλύτεροι απ' ό,τι φαίνονται."""
def cut(text, lo, hi, n, nospace):
    lines = text.split('\n'); out = set()
    while len(out) < n:
        l = r.choice(lines); k = r.randint(lo, hi); i = r.randrange(0, len(l) - k)
        s = l[i:i+k]
        if s != s.strip(): continue
        if r.random() < nospace: s = s.replace(' ', '')
        out.add(s)
    return sorted(out)
open('page.txt', 'w').write(en + '\n'); open('greek.txt', 'w').write(el + '\n')
for name, text, n in (('en', en, 60), ('el', el, 40)):
    pw = cut(text, 8, 16, n, 0.3)
    open(name + '.hash', 'w').write(''.join(hashlib.md5(p.encode()).hexdigest() + '\n' for p in pw))
PY
