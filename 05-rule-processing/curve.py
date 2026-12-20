#!/usr/bin/env python3
# curve.py RULES LOG WORDS TARGETS [STEP] -- accounts solved after each rule, the rules taken in file
# order.  Output: rules<TAB>solved, from 0 (the words themselves) to the last rule, every STEP rules
# (default 1) and the last; the data of the chart in section "Fit and held-out".
import sys, collections
rules, log, words, targets = sys.argv[1:5]
step = int(sys.argv[5]) if len(sys.argv) > 5 else 1
tc = collections.Counter(l.rstrip('\n') for l in open(targets, encoding='latin-1'))
done = set(l.rstrip('\n') for l in open(words, encoding='latin-1')) & set(tc)
hits = collections.defaultdict(set)
for l in open(log, encoding='latin-1'):
    w, rest = l.rstrip('\n').split(':', 1)
    r, res = rest.rsplit(':', 1)
    hits[r].add(res)
n = sum(tc[t] for t in done)
print('0\t%d' % n)
rl = [l.rstrip('\n') for l in open(rules, encoding='latin-1')]
for i, r in enumerate(rl, 1):
    new = hits[r] - done
    done |= new
    n += sum(tc[t] for t in new)
    if i % step == 0 or i == len(rl):
        print('%d\t%d' % (i, n))
