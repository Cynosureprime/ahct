#!/bin/sh
# make-media.sh -- slider/uSlider on conversations (section "Word generation").  One invented
# dialogue rendered three ways: chat.log (timestamped chat with handles, tags, links and emoji),
# film.srt (subtitles, wrapped at 32 characters) and script.txt (a screenplay, wrapped at 35).
# media.hash is the MD5 of 60 phrases taken from what was said, 8 to 20 characters.
python3 - <<'PY'
import random, hashlib, textwrap
r = random.Random(7601)
said = [
 ('MAYA', 'Did anyone else see the lights over the harbour last night?'),
 ('OWEN', 'I thought it was the ferry coming in late again.'),
 ('MAYA', 'Ferries do not fly, Owen. They were moving straight up.'),
 ('JUNE', 'My grandmother used to call those the dancing lanterns.'),
 ('OWEN', 'Your grandmother also kept seventeen cats in one kitchen.'),
 ('JUNE', 'Eighteen, if you count the one that lived in the oven.'),
 ('MAYA', 'Meet me at the old pier at midnight and bring the camera.'),
 ('OWEN', 'Only if somebody else carries the thermos this time.'),
 ('JUNE', 'Fine, but I am not walking past the lighthouse again.'),
 ('MAYA', 'Nothing lives in that lighthouse except pigeons and rust.'),
 ('OWEN', 'Tell that to whatever was singing in there on Tuesday.'),
 ('JUNE', 'That was the wind in the broken window, you coward.'),
 ('MAYA', 'Lights again, right now, look out to the east, quickly!'),
 ('OWEN', 'Okay, that is definitely not the ferry this time.'),
 ('JUNE', 'Grandma was right about the dancing lanterns after all.'),
]
emoji = ['\U0001F440', '\U0001F319', '\U0001F4F7', '\U0001F631', '✨']
# chat.log
with open('chat.log', 'w') as f:
    t = 23 * 60 + 2
    for who, s in said:
        tag = ' #' + r.choice(['harbourlights', 'dancinglanterns', 'oldpier']) if r.random() < 0.4 else ''
        url = ' https://pic.example/' + ''.join(r.choice('abcdefghjk23456789') for _ in range(8)) if r.random() < 0.2 else ''
        em = ' ' + r.choice(emoji) if r.random() < 0.5 else ''
        f.write('[%02d:%02d] <@%s_%d> %s%s%s%s\n' % (t // 60 % 24, t % 60, who.lower(), r.randrange(10, 99), s, em, tag, url))
        t += r.randint(1, 4)
# film.srt
with open('film.srt', 'w') as f:
    ms = 61000
    for i, (who, s) in enumerate(said, 1):
        lines = textwrap.wrap(s, 32)
        a, b = ms, ms + 2200 + 60 * len(s)
        fmt = lambda x: '%02d:%02d:%02d,%03d' % (x // 3600000, x // 60000 % 60, x // 1000 % 60, x % 1000)
        if r.random() < 0.3: lines = ['<i>' + l + '</i>' for l in lines]
        f.write('%d\n%s --> %s\n%s\n\n' % (i, fmt(a), fmt(b), '\n'.join(lines)))
        ms = b + 400
# script.txt
with open('script.txt', 'w') as f:
    f.write('EXT. HARBOUR WALL - NIGHT\n\n')
    for who, s in said:
        f.write(' ' * 20 + who + '\n')
        if r.random() < 0.25: f.write(' ' * 15 + '(whispering)\n')
        for l in textwrap.wrap(s, 35): f.write(' ' * 10 + l + '\n')
        f.write('\n')
# phrases: from the sentences, starting at a word, with spaces kept or removed, some lowercased
out = set()
while len(out) < 60:
    s = r.choice(said)[1].rstrip('.!?')
    w = s.split(' ')
    i = r.randrange(len(w)); j = i + 1
    p = ' '.join(w[i:j])
    while len(p) < 8 and j < len(w): j += 1; p = ' '.join(w[i:j])
    while j < len(w) and len(p + ' ' + w[j]) <= 20 and r.random() < 0.6: p += ' ' + w[j]; j += 1
    p = p.strip(',')
    if not 8 <= len(p) <= 20: continue
    x = r.random()
    if x < 0.35: p = p.replace(' ', '')
    elif x < 0.55: p = p.replace(' ', '').lower()
    out.add(p)
open('media.txt', 'w').write('\n'.join(sorted(out)) + '\n')
open('media.hash', 'w').write(''.join(hashlib.md5(p.encode()).hexdigest() + '\n' for p in sorted(out)))
PY
