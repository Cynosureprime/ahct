#!/usr/bin/env python3
# gen3.py -- invented data for chapter "Correlation and cost", section "Length limits".
# One site's 200 accounts, hashed twice: oldunix.txt is userid:DESCRYPT, from a system that saw
# only the first eight characters, and newweb.txt is userid:SHA512CRYPT (5,000 rounds) of the
# whole password.  180 passwords follow one habit: a word from words.dic of 4 to 10 letters,
# capitalized half the time, a year from 1950 to 2010, and a "!" a third of the time.  20 are
# random.  truth3.txt (userid:password) is for checking, not for the reader.
import random, os
from passlib.hash import des_crypt, sha512_crypt
r = random.Random(1977)
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'words.dic')
words = [w.strip() for w in open(D) if w.strip().isalpha() and w.strip().islower() and 4 <= len(w.strip()) <= 10]
S = './0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'
def pw():
    w = r.choice(words)
    if r.random() < .5: w = w.capitalize()
    return w + str(r.randint(1950, 2010)) + ('!' if r.random() < 1 / 3 else '')
def strong():
    return ''.join(r.choice('abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789') for _ in range(12))
ids = r.sample(range(1000, 9999), 200)
pw_of = {u: (strong() if i < 20 else pw()) for i, u in enumerate(ids)}
r.shuffle(ids)
des = ''.join('%d:%s\n' % (u, des_crypt.hash(pw_of[u], salt=''.join(r.choice(S) for _ in range(2)))) for u in ids)
r.shuffle(ids)
web = ''.join('%d:%s\n' % (u, sha512_crypt.using(rounds=5000, salt=''.join(r.choice(S) for _ in range(16))).hash(pw_of[u])) for u in ids)
open('oldunix.txt', 'w').write(des)
open('newweb.txt', 'w').write(web)
open('truth3.txt', 'w').write(''.join('%d:%s\n' % (u, pw_of[u]) for u in sorted(pw_of)))
