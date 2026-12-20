#!/usr/bin/env python3
# gen.py -- invented data for chapter "Crack-resistant hash lists".  Output is generated;
# never check it into RCS.  Plaintexts come from ../words.dic.  truth.txt is for checking,
# not for the reader.
#   mystery.txt  340 hashes of an unknown type: 300 are sha1(sha256(sha256(pass))) in hex,
#                mdxfind e613, of a word (weighted 1/rank) as is, capitalised, or with 1 or
#                123 added; 40 are random.
#   corp.txt     50 userid:bcrypt, cost 4, from a site whose policy is 10 or more characters
#                with an uppercase letter, a lowercase letter and a digit.  40 are a
#                capitalised word from the top 200 of words.dic, a year 1990-2025 and
#                perhaps a !; 10 are random 12-character strings that meet the policy.
#   one.txt      one userid:sha512crypt, 5,000 rounds: the password is built from the name
#                of the system the account was on.
#   context.txt  the words known about that account: its user name, the person, the system.
import random, os, hashlib, bcrypt
from passlib.hash import sha512_crypt
r = random.Random(2026)
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'words.dic')
bad = ('nig', 'fuck', 'sex', 'cunt', 'cock', 'pussy', 'bitch', 'tits', 'porn', 'slut', 'whore',
       'nuts', 'asshole', 'candyass', 'horny', 'playmate', 'prissy', 'dookie', 'dope', 'phat', 'spunk')
allw = [w.strip() for w in open(D)]
ok = [w for w in allw if w.isalpha() and not any(b in w for b in bad)]
truth = []

# mystery.txt
def e613(p):
    s = lambda b: hashlib.sha256(b).hexdigest().encode()
    return hashlib.sha1(s(s(p.encode()))).hexdigest()
wt = [1 / (i + 1) for i in range(len(ok))]
lines = []
for w in r.choices(ok, weights=wt, k=300):
    w = r.choice([w, w.capitalize(), w + '1', w + '123'])
    lines.append(e613(w)); truth.append('mystery:' + w)
lines += [''.join(r.choice('0123456789abcdef') for _ in range(40)) for _ in range(40)]
r.shuffle(lines)
open('mystery.txt', 'w').write(''.join(l + '\n' for l in lines))

# corp.txt
B64 = './ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'
def bc(s):  # the salt comes from r, so the data is the same on every run
    salt = '$2b$04$' + ''.join(r.choice(B64) for _ in range(21)) + r.choice('.Oeu')
    return bcrypt.hashpw(s.encode(), salt.encode()).decode()
top = [w for w in allw[:200] if w in ok and len(w) >= 5]
pw = []
while len(pw) < 40:
    p = r.choice(top).capitalize() + str(r.randint(1990, 2025)) + r.choice(['', '!'])
    if len(p) >= 10 and p not in pw:
        pw.append(p)
A = 'abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
while len(pw) < 50:
    p = ''.join(r.choice(A) for _ in range(12))
    if any(c.isupper() for c in p) and any(c.islower() for c in p) and any(c.isdigit() for c in p):
        pw.append(p)
r.shuffle(pw)
open('corp.txt', 'w').write(''.join('u%04d:%s\n' % (3000 + i, bc(p)) for i, p in enumerate(pw)))
truth += ['corp:' + p for p in pw]

# one.txt
S = B64[2:]
one = 'Harbour2021!'
open('one.txt', 'w').write('kfairweather:%s\n' % sha512_crypt.using(
    rounds=5000, salt=''.join(r.choice(S) for _ in range(16))).hash(one))
truth.append('one:' + one)
open('context.txt', 'w').write('karen\nfairweather\nkfairweather\nharbourview\nharbour\nview\n')
open('truth.txt', 'w').write(''.join(t + '\n' for t in truth))
