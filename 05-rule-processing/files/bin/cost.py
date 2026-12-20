#!/usr/bin/env python3
# cost.py -- the cost of a rule file on a test set, computed from plaintexts, with no hashing.
#
#   procrule -t 1 -A -r RULES WORDS > STREAM
#   cost.py [-w] [-s] [-p] [-a N,...] WORDS RULES STREAM TARGETS
#
# STREAM is procrule's every (rule, word) result, rule by rule, the words in order within each
# rule (-t 1 keeps that order).  TARGETS is the test set, one password per account.  Each word
# is tried as it is as well as through the rules, in one of two orders:
#   default  rule by rule: every word as it is, then each rule on every word, then the next
#            rule (John, procrule)
#   -w       word by word: one word as it is and through every rule, then the next word
#            (hashcat, mdxfind -r)
#   -k N     the first N rules rule by rule, then the rest word by word: a small set of the best
#            rules as one run, the rest as a second run on the accounts left
# A calculation is one candidate against one hash:
#   default  unsalted: a candidate costs 1, whatever the number of hashes
#   -s       salted: a candidate costs one calculation for each account not yet solved
#   -p       policy: a candidate the policy refuses (10 or more characters, an uppercase letter,
#            a lowercase letter, a digit) is dropped before hashing and costs nothing
# A marker line from -A (:SAME, :REJECT, ...) is no candidate and costs nothing.
# Prints: accounts, solved, calculations, then the calculations at which each -a count was
# reached ("-" if it never was).
import sys, getopt, collections
opts, (words, rules, stream, targets) = getopt.getopt(sys.argv[1:], 'wspa:k:')
o = dict(opts)
W = [l.rstrip('\n') for l in open(words, encoding='latin-1')]
R = sum(1 for _ in open(rules, encoding='latin-1'))
S = [l.rstrip('\n') for l in open(stream, encoding='latin-1')]
assert len(S) == R * len(W), 'stream is %d lines, expected %d x %d' % (len(S), R, len(W))
left = collections.Counter(l.rstrip('\n') for l in open(targets, encoding='latin-1'))
n = sum(left.values())
at = sorted(int(x) for x in o.get('-a', '').split(',') if x)
policy = lambda c: (len(c) >= 10 and any(x.isupper() for x in c) and any(x.islower() for x in c)
                    and any(x.isdigit() for x in c))

def candidates():
    if '-k' in o:
        k = int(o['-k'])
        yield from W
        yield from S[:k * len(W)]
        for j in range(len(W)):
            for i in range(k, R):
                yield S[i * len(W) + j]
    elif '-w' in o:
        for j in range(len(W)):
            yield W[j]
            for i in range(R):
                yield S[i * len(W) + j]
    else:
        yield from W
        yield from S

calc = solved = 0
unsolved = n
reached = {}
for c in candidates():
    if c.startswith(':') or ('-p' in o and not policy(c)):
        continue
    calc += unsolved if '-s' in o else 1
    k = left.pop(c, 0)
    if k:
        solved += k; unsolved -= k
        for a in at:
            if a not in reached and solved >= a:
                reached[a] = calc
print(n, solved, calc, *[reached.get(a, '-') for a in at], sep='\t')
