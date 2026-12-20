import sys, random, hashlib
r = random.Random(4070)
w = sorted(set(l.strip() for l in open('words.dic') if l.strip().isalpha() and len(l.strip()) >= 4))
dom = ['example.com', 'example.net', 'example.org', 'gmail.com']
def dot(s):
    return ''.join(c + ('.' if i < len(s) - 1 and r.random() < 0.25 else '') for i, c in enumerate(s))
loc = r.sample(w, 400)
addr = []
for x in loc:
    d = r.choice(dom)
    addr.append((dot(x) if d == 'gmail.com' else x) + '@' + d)
open('addresses.txt', 'w').write('\n'.join(addr) + '\n')
p = []
a = r.sample(addr, 400)
for x in a[:100]: p.append(x)                                   # as listed
for x in a[100:200]: l, d = x.split('@'); p.append(l + '%02d' % r.randrange(100) + '@' + d)
for x in a[200:300]: l, d = x.split('@'); p.append(l.upper() + '@' + d)
g = [x for x in addr if x.endswith('@gmail.com')]
for x in r.sample(g, 50):                                       # another dotting of a gmail address
    l = x.split('@')[0].replace('.', '')
    while True:
        y = dot(l)
        if y + '@gmail.com' != x: break
    p.append(y + '@gmail.com')
nong = [x for x in addr if not x.endswith('@gmail.com')]
for x in r.sample(nong, 50):                                    # same local part, another domain
    l, d = x.split('@'); p.append(l + '@' + r.choice([e for e in dom if e != d and e != 'gmail.com']))
open('plain.txt', 'w').write('\n'.join(p) + '\n')
open('hashes.txt', 'w').write(''.join(hashlib.md5(x.encode()).hexdigest() + '\n' for x in p))
open('upper.rule', 'w').write('u\n')
open('domains.txt', 'w').write(''.join('@' + d + '\n' for d in dom))
