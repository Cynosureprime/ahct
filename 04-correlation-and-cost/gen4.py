#!/usr/bin/env python3
# gen4.py -- invented data for chapter "Correlation and cost", section "Generated passwords and salts".
# gen.txt: 300 MD5CRYPT hashes from one generator: a word from a fixed set of 8 (all in words.dic),
#   one digit, one symbol from "!#*".  10 more are random.
# pepper.txt: 200 MD5 hashes made as md5(salt.pass) with one salt for every account, a word from
#   words.dic.  20 passwords are among the first 20 lines of words.dic; the rest are a word and
#   two digits.
# truth4.txt is for checking, not for the reader.
import random, os, hashlib
from passlib.hash import md5_crypt
r = random.Random(2024)
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'words.dic')
allw = [w.strip() for w in open(D)]
words = [w for w in allw if w.isalpha() and w.islower() and 4 <= len(w) <= 8]
S = './0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'
vocab = r.sample(words, 8)
gen = [r.choice(vocab) + str(r.randint(0, 9)) + r.choice('!#*') for _ in range(300)]
gen += [''.join(r.choice('abcdefghijkmnopqrstuvwxyz23456789!#*') for _ in range(9)) for _ in range(10)]
r.shuffle(gen)
g = [md5_crypt.using(salt=''.join(r.choice(S) for _ in range(8))).hash(p) for p in gen]
salt = r.choice(words)
pep = [r.choice(allw[:20]) for _ in range(20)] + [r.choice(words) + '%02d' % r.randint(0, 99) for _ in range(180)]
r.shuffle(pep)
open('gen.txt', 'w').write(''.join(h + '\n' for h in g))
open('pepper.txt', 'w').write(''.join(hashlib.md5((salt + p).encode()).hexdigest() + '\n' for p in pep))
open('truth4.txt', 'w').write('vocab:' + ' '.join(vocab) + '\nsalt:' + salt + '\n'
                              + ''.join('gen:%s\n' % p for p in gen) + ''.join('pepper:%s\n' % p for p in pep))
