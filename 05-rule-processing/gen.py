#!/usr/bin/env python3
# gen.py -- invented data for section "Testing a rule set".  Output is generated; never check
# it into RCS.  Base words come from ../words.dic.
#   site1.train, site1.test  5,000 accounts each, one password per line, from one site's habits.
#                            Words are weighted 1/rank^0.6; the digits, pairs and years people add
#                            are weighted 1/rank too, the commonest (1, recent years) first.
#   steep.train, steep.test  the same habits with the words weighted 1/rank, much steeper, and every
#                            digit, pair and year equally likely: words concentrated, rules flat
#   site2.txt                5,000 accounts from a second site with other habits
#   corp.train, corp.test    2,000 accounts each from a site that enforces a policy: 10 or more
#                            characters, an uppercase letter, a lowercase letter and a digit
#   broad.rule               a general rule file, the kind collected over years
import random, os
r = random.Random(512)
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'words.dic')
bad = ('nig', 'fuck', 'sex', 'cunt', 'cock', 'pussy', 'bitch', 'tits', 'porn', 'slut', 'whore',
       'nuts', 'asshole', 'candyass', 'horny', 'playmate', 'prissy', 'dookie', 'dope', 'phat', 'spunk')
ok = [w for w in (l.strip() for l in open(D)) if w.isalpha() and not any(b in w for b in bad)]
zipf = lambda n, a=1.0: [1 / (i + 1) ** a for i in range(n)]
WT = zipf(len(ok), 0.6)
word = lambda: r.choices(ok, weights=WT)[0]
DIG = '1234567890'
PAIRS = ['%02d' % i for i in range(100)]
random.Random(3).shuffle(PAIRS)
YEARS = [str(y) for y in range(2025, 1959, -1)]
SKEW = True
pick = lambda L: r.choices(L, weights=zipf(len(L)))[0] if SKEW else r.choice(L)
d = lambda n: pick(DIG) if n == 1 else pick(PAIRS) if n == 2 else ''.join(pick(DIG) for _ in range(n))
year = lambda: pick(YEARS)
leet = lambda w: w.replace('a', '@').replace('o', '0')
rand = lambda: ''.join(r.choice('abcdefghijkmnopqrstuvwxyz23456789') for _ in range(10))

def site1():
    w = word()
    return r.choices([
        lambda: w, lambda: w + d(1), lambda: w + d(2), lambda: w + '123', lambda: w + year(),
        lambda: w.capitalize() + year(), lambda: w.capitalize() + d(2), lambda: w.upper(),
        lambda: leet(w) + d(2), lambda: rand()],
        weights=[15, 12, 10, 5, 10, 12, 6, 3, 5, 10])[0]()

def site2():  # other habits: digits in front, a ! on the end, reversed words
    w = word()
    return r.choices([
        lambda: w, lambda: d(1) + w, lambda: d(2) + w, lambda: w + '!', lambda: w + d(1),
        lambda: w[::-1], lambda: w.capitalize() + '!', lambda: rand()],
        weights=[20, 12, 8, 12, 10, 6, 10, 10])[0]()

def corp():  # the users meet the policy the way people do: capital first, digits last
    while True:
        w = word()
        p = r.choices([
            lambda: w.capitalize() + year(), lambda: w.capitalize() + year() + '!',
            lambda: w.capitalize() + d(2) + '!', lambda: w.capitalize() + '123!',
            lambda: w.capitalize() + d(4), lambda: leet(w).capitalize() + year(),
            lambda: rand().capitalize() + d(1)],
            weights=[25, 20, 10, 8, 12, 5, 10])[0]()
        if len(p) >= 10 and any(c.isupper() for c in p) and any(c.islower() for c in p) \
                and any(c.isdigit() for c in p):
            return p

def out(name, f, n):
    open(name, 'w').write(''.join(f() + '\n' for _ in range(n)))
out('site1.train', site1, 5000); out('site1.test', site1, 5000)
WT0, WT, SKEW = WT, zipf(len(ok)), False
out('steep.train', site1, 5000); out('steep.test', site1, 5000)
WT, SKEW = WT0, True
out('site2.txt', site2, 5000)
out('corp.train', corp, 2000); out('corp.test', corp, 2000)

# broad.rule: case, one and two digits appended or prepended, 123, years, years capitalised,
# with !, leet with two digits.  Written in no particular order of value, as such files are.
rules = ['l', 'c', 'u', 'r', '$!', 'c $!', '$1 $2 $3', 'c $1 $2 $3 $!']
rules += ['$%d' % i for i in range(10)] + ['^%d' % i for i in range(10)]
rules += ['$%d $%d' % (i // 10, i % 10) for i in range(100)]
rules += ['^%d ^%d' % (i % 10, i // 10) for i in range(100)]
rules += ['c $%d $%d' % (i // 10, i % 10) for i in range(100)]
rules += ['c $%d $%d $!' % (i // 10, i % 10) for i in range(100)]
for y in range(1950, 2026):
    s = ' '.join('$' + c for c in str(y))
    rules += [s, 'c ' + s, 'c ' + s + ' $!']
rules += ['sa@ so0 $%d $%d' % (i // 10, i % 10) for i in range(100)]
r.shuffle(rules)
open('broad.rule', 'w').write('\n'.join(rules) + '\n')
