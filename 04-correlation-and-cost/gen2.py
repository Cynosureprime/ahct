#!/usr/bin/env python3
# gen2.py -- invented data for chapter "Correlation and cost", section "Fast and slow hashes".
# A site that wrapped its old unsalted MD5 hashes in bcrypt (cost 4) without waiting for its users
# to log in: newsite.txt is userid:bcrypt(md5hex(pass)), 200 accounts.  oldsite.txt is userid:md5,
# 400 accounts from an earlier breach of the same site.  150 users are in both: 110 kept their
# password, 40 changed it; 50 are new.
# Every password comes from one habit of the site's users: a base word from a set of 40 (hidden
# here in words.dic), capitalized half the time, a year from 1980 to 2010, and a "!" a third of
# the time.  20 of the old accounts have random passwords instead.
# truth.txt (category:userid:password) is for checking, not for the reader.
import random, hashlib, os, bcrypt
r = random.Random(1980)
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'words.dic')
words = [w.strip() for w in open(D) if w.strip().isalpha() and w.strip().islower() and 4 <= len(w.strip()) <= 8]
base = r.sample(words, 40)
md5 = lambda s: hashlib.md5(s.encode()).hexdigest()
B64 = './ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'
def bc(s):  # the salt comes from r, so the data is the same on every run
    salt = '$2b$04$' + ''.join(r.choice(B64) for _ in range(21)) + r.choice('.Oeu')
    return bcrypt.hashpw(s.encode(), salt.encode()).decode()
def pw():
    w = r.choice(base)
    if r.random() < .5: w = w.capitalize()
    return w + str(r.randint(1980, 2010)) + ('!' if r.random() < 1 / 3 else '')
def strong():
    return ''.join(r.choice('abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789') for _ in range(10))
ids = r.sample(range(1000, 9999), 450)
old = {}; new = {}; truth = []
for i, u in enumerate(ids[:400]):
    old[u] = strong() if i < 20 else pw()
both = ids[20:170]                      # 150 users in both, none of them random
for k, u in enumerate(both):
    if k < 110: new[u] = old[u]; truth.append('same:%d:%s' % (u, new[u]))
    else:
        p = pw()
        while p == old[u]: p = pw()
        new[u] = p; truth.append('changed:%d:%s' % (u, p))
for u in ids[400:450]:
    new[u] = pw(); truth.append('new:%d:%s' % (u, new[u]))
for u in ids[:400]:
    truth.append('old:%d:%s' % (u, old[u]))
ou = list(old); r.shuffle(ou)
nu = list(new); r.shuffle(nu)
open('oldsite.txt', 'w').write(''.join('%d:%s\n' % (u, md5(old[u])) for u in ou))
open('newsite.txt', 'w').write(''.join('%d:%s\n' % (u, bc(md5(new[u]))) for u in nu))
open('truth2.txt', 'w').write('\n'.join(truth) + '\n')
