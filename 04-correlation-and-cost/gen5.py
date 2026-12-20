#!/usr/bin/env python3
# gen5.py -- invented data for chapter "Correlation and cost", section "Running slow hashes".
# slow.txt: 40 bcrypt hashes, cost 5.  30 passwords are a word from words.dic, chosen with the
#   weight 1/rank, so words near the top of the list are the common ones, as in real data; each is
#   used as is, capitalised, uppercased, or with a 1 added.  10 are random.
# a.rule and b.rule: two small rule files that a reader might merge.
# truth5.txt is for checking, not for the reader.
import random, os, bcrypt
r = random.Random(1999)
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'words.dic')
allw = [w.strip() for w in open(D)]
B64 = './ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'
def bc(s):  # the salt comes from r, so the data is the same on every run
    salt = '$2b$05$' + ''.join(r.choice(B64) for _ in range(21)) + r.choice('.Oeu')
    return bcrypt.hashpw(s.encode(), salt.encode()).decode()
wt = [1 / (i + 1) for i in range(len(allw))]
pw = []
for w in r.choices(allw, weights=wt, k=30):
    f = r.choice(['', 'c', 'u', '1', 'c1'])
    if 'c' in f: w = w.capitalize()
    if 'u' in f: w = w.upper()
    if '1' in f: w += '1'
    pw.append(w)
pw += [''.join(r.choice('abcdefghijkmnopqrstuvwxyz23456789') for _ in range(10)) for _ in range(10)]
r.shuffle(pw)
open('slow.txt', 'w').write(''.join(bc(p) + '\n' for p in pw))
open('a.rule', 'w').write(':\nc\nu\n$1\n')
open('b.rule', 'w').write('l\nT0\nt\n$1\nc $1\n')
open('truth5.txt', 'w').write(''.join('slow:%s\n' % p for p in pw))
