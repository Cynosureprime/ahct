#!/usr/bin/env python3
# gen.py -- invented data for chapter "Correlation and cost", section "Correlation".
# A forum built like the one in the 2015 Ashley Madison leak: each account has a bcrypt hash
# (cost 5 here, to keep the example fast) and a login key, an MD5 token made from the user
# name and the password, both lowercased.  forum.txt is
#   userid:username:email:joined:loginkey:bcrypt
# 600 accounts, by how the login key was made:
#   300 md5(lc(user)."::".lc(pass))                                       (mdxfind e432 MD5AM)
#    60 md5(lc(user)."::".lc(pass).":".lc(email).":73@^bhhs&#@&^@8@*$")   (mdxfind e433 MD5AM2)
#   240 md5(lc(user)."::".lc(bcrypt)): the later code, which hashes the bcrypt string instead.
#       Of these, 60 use the password they have at shop.txt, 60 a small edit of it
#       (c, $!, $1, c $!), 30 the user name and the year joined, 90 a random string.
# The token passwords are 50% lowercase, 30% capitalized, 5% uppercase, 15% with one inner
# letter in capitals.  User names are 30% capitalized.
# shop.txt is another site's breach, email:sha1, 300 accounts, 120 of them forum users.
# truth.txt (category:userid:password) is for checking, not for the reader.
import random, hashlib, os, bcrypt
r = random.Random(4096)
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'words.dic')
words = [w.strip() for w in open(D) if w.strip().isalpha() and w.strip().islower() and 4 <= len(w.strip()) <= 9]
AM2 = ':73@^bhhs&#@&^@8@*$'
md5 = lambda s: hashlib.md5(s.encode()).hexdigest()
sha1 = lambda s: hashlib.sha1(s.encode()).hexdigest()
B64 = './ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'
def bc(s):  # the salt comes from r, so the data is the same on every run
    salt = '$2b$05$' + ''.join(r.choice(B64) for _ in range(21)) + r.choice('.Oeu')
    return bcrypt.hashpw(s.encode(), salt.encode()).decode()
def low(): return r.choice(words) + '%02d' % r.randrange(100)
def cased(p):
    k = r.random()
    if k < .50: return p
    if k < .80: return p.capitalize()
    if k < .85: return p.upper()
    i = r.randrange(1, len(p) - 2)
    return p[:i] + p[i].upper() + p[i + 1:]
edits = [str.capitalize, lambda s: s + '!', lambda s: s + '1', lambda s: s.capitalize() + '!']
mails = ['mail.example', 'post.example', 'inbox.example']
names = set(); users = []
while len(users) < 600:
    n = r.choice('abcdefghjklmnprstw') + r.choice(words)
    if n in names: continue
    names.add(n)
    users.append(dict(id=10000 + len(users) * 7 + r.randrange(7),
                      name=n.capitalize() if r.random() < .3 else n, email=n + '@' + r.choice(mails),
                      joined='%d-%02d-%02d' % (r.randint(2008, 2014), r.randint(1, 12), r.randint(1, 28))))
cats = ['am'] * 300 + ['am2'] * 60 + ['shop'] * 60 + ['changed'] * 60 + ['account'] * 30 + ['random'] * 90
r.shuffle(cats)
shop = []; truth = []; out = []
for u, c in zip(users, cats):
    if c in ('am', 'am2'): p = cased(low())
    elif c == 'shop': p = low(); shop.append((u['email'], p))
    elif c == 'changed':
        old = low(); shop.append((u['email'], old)); p = r.choice(edits)(old)
    elif c == 'account':
        p = (u['name'].lower() if r.random() < .5 else u['name'].capitalize()) + u['joined'][:4]
    else:
        p = ''.join(r.choice('abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789') for _ in range(12))
    b = bc(p); lu = u['name'].lower()
    if c == 'am': key = md5(lu + '::' + p.lower())
    elif c == 'am2': key = md5(lu + '::' + p.lower() + ':' + u['email'].lower() + AM2)
    else: key = md5(lu + '::' + b.lower())
    out.append('%d:%s:%s:%s:%s:%s' % (u['id'], u['name'], u['email'], u['joined'], key, b))
    truth.append('%s:%d:%s' % (c, u['id'], p))
while len(shop) < 300:
    n = r.choice('abcdefghjklmnprstw') + r.choice(words)
    if n not in names: names.add(n); shop.append((n + '@' + r.choice(mails), low()))
r.shuffle(shop)
open('forum.txt', 'w').write('\n'.join(out) + '\n')
open('shop.txt', 'w').write(''.join('%s:%s\n' % (e, sha1(p)) for e, p in shop))
open('truth.txt', 'w').write('\n'.join(truth) + '\n')
