#!/bin/sh
# make-keylog.sh -- keystroke-log example (chapter "Word generation"): invented logins only.
# keylog.txt   what a keylogger writes: a header per window ([date time] [title]), then the keys,
#              characters as produced, special keys as [BACKSPACE] [DEL] [LEFT] [RIGHT] [TAB]
#              [ENTER] [CTRL+V].  200 logins:
#                100 typed clean, 40 with a typo fixed by backspace, 15 with a letter put back
#                with the arrow keys, 15 a wrong attempt and then the right one, 30 pasted;
#              25 more from one machine with a German keyboard read as US (y and z swapped);
#              40 search lines.
# stealer.txt  a stealer log: URL/Username/Password records.  20 of the 30 pasted passwords
#              (a browser saved them) and 60 others.
# target.hash  MD5 of every true password (305).
# truth.txt    category:password, for checking, not for the reader.
# replay.awk   the replay script the section prints.
D=.
python3 - "$D/words.dic" <<'PY'
import random, hashlib, sys
r = random.Random(2003)
words = [w.strip() for w in open(sys.argv[1]) if w.strip().isalpha() and w.strip().islower()]
yz = [w for w in words if ('y' in w or 'z' in w)]
near = {}
rows = ['1234567890', 'qwertyuiop', 'asdfghjkl', 'zxcvbnm']
for y, row in enumerate(rows):
    for x, c in enumerate(row):
        near[c] = [rows[y][i] for i in (x - 1, x + 1) if 0 <= i < len(row)]
def pw(pool=words):
    w = r.choice(pool); k = r.random()
    if k < .40: return w + '%02d' % r.randrange(100)
    if k < .70: return w.capitalize() + str(r.randint(1980, 2024))
    if k < .85: return w + r.choice(words)
    return w + r.choice('!@#$') + str(r.randrange(10))
first = 'abcdefghijklmnoprstw'
def user(): return r.choice(first) + r.choice(words)
seen = set()
def fresh(pool=words):
    while True:
        p = pw(pool)
        if p not in seen: seen.add(p); return p
sites = [('Sign in - Mail', 'mail.example'), ('Log in - Forum', 'forum.example'),
         ('Account - Shop', 'shop.example'), ('VPN Login', 'vpn.example'),
         ('Online Banking', 'bank.example')]
de = ['Anmelden - Post', 'Anmelden - Bank', 'Anmelden - Forum']
t = 0
def stamp(title):
    global t
    t += r.randint(40, 4000)
    d, s = divmod(t, 86400)
    return '[2026-03-%02d %02d:%02d:%02d] [%s]' % (1 + d % 28, s // 3600, s // 60 % 60, s % 60, title)
def typo(p):
    i = r.randrange(1, len(p)); c = p[i - 1].lower()
    wrong = r.choice(near.get(c, ['x']))
    late = r.randint(0, min(2, len(p) - i))
    return p[:i - 1] + wrong + p[i:i + late] + '[BACKSPACE]' * (late + 1) + p[i - 1:]
def arrow(p):
    i = r.randrange(1, len(p) - 1)
    return p[:i] + p[i + 1:] + '[LEFT]' * (len(p) - i - 1) + p[i] + '[RIGHT]' * (len(p) - i - 1)
def wrong(p):
    i = r.randrange(len(p))
    return p[:i] + p[i + 1:]
log = []; truth = []; stealer = []
kinds = ['clean'] * 100 + ['typo'] * 40 + ['arrow'] * 15 + ['retry'] * 15 + ['pasted'] * 30
r.shuffle(kinds)
saved = 0
for k in kinds:
    title, host = r.choice(sites); u = user(); p = fresh()
    truth.append((k, p))
    keys = {'clean': p, 'typo': typo(p) if k == 'typo' else p,
            'arrow': arrow(p) if k == 'arrow' else p, 'pasted': '[CTRL+V]'}.get(k, p)
    if k == 'retry':
        log.append(stamp(title)); log.append(u + '[TAB]' + wrong(p) + '[ENTER]')
    log.append(stamp(title)); log.append(u + '[TAB]' + keys + '[ENTER]')
    if k == 'pasted' and saved < 20:
        saved += 1; stealer.append((host, u, p))
    if r.random() < .15:
        q = ' '.join(r.choice(words) for _ in range(r.randint(1, 3)))
        log.append(stamp('Search - Browser')); log.append(q + '[ENTER]')
swap = str.maketrans('yzYZ', 'zyZY')
for _ in range(25):
    u = user(); p = fresh(yz)
    truth.append(('german', p))
    log.append(stamp(r.choice(de))); log.append(u.translate(swap) + '[TAB]' + p.translate(swap) + '[ENTER]')
n = sum(1 for l in log if l.startswith('[2026') and 'Search' in l)
while n < 40:
    q = ' '.join(r.choice(words) for _ in range(r.randint(1, 3)))
    log.append(stamp('Search - Browser')); log.append(q + '[ENTER]'); n += 1
for _ in range(60):
    title, host = r.choice(sites); p = fresh()
    truth.append(('stealer', p)); stealer.append((host, user(), p))
r.shuffle(stealer)
open('keylog.txt', 'w').write('\n'.join(log) + '\n')
open('stealer.txt', 'w').write(''.join(
    'URL: https://%s/login\nUsername: %s\nPassword: %s\nApplication: Browser\n===============\n' % s
    for s in stealer))
hs = [hashlib.md5(p.encode()).hexdigest() for k, p in truth]
r.shuffle(hs)
open('target.hash', 'w').write('\n'.join(hs) + '\n')
open('truth.txt', 'w').write(''.join(k + ':' + p + '\n' for k, p in truth))
PY
cat > replay.awk <<'AWK'
/^\[[0-9-]+ [0-9:]+\] \[/ { next }
{
    s = $0; buf = ""; cur = 0; paste = 0
    while (s != "") {
        if (match(s, /^\[[A-Z+]+\]/)) {
            k = substr(s, 2, RLENGTH - 2); s = substr(s, RLENGTH + 1)
            if (k == "BACKSPACE" && cur > 0) { buf = substr(buf, 1, cur - 1) substr(buf, cur + 1); cur-- }
            else if (k == "DEL") buf = substr(buf, 1, cur) substr(buf, cur + 2)
            else if (k == "LEFT" && cur > 0) cur--
            else if (k == "RIGHT" && cur < length(buf)) cur++
            else if (k == "CTRL+V") paste = 1
            else if (k == "TAB" || k == "ENTER") {
                if (buf != "" && !paste) print buf
                buf = ""; cur = 0; paste = 0
            }
        } else {
            buf = substr(buf, 1, cur) substr(s, 1, 1) substr(buf, cur + 1); cur++
            s = substr(s, 2)
        }
    }
}
AWK
