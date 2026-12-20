#!/usr/bin/env python3
# greedy.py LOG WORDS TARGETS N > ranked  -- lazy-greedy max coverage over a procrule -l log.
# Each output line: gain<TAB>cumulative<TAB>rule.  The bare words count as covered first,
# since mdxfind always tries the word itself.
import sys, heapq
log, words, targets, n = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
import collections
tcount = collections.Counter(l.rstrip('\n') for l in open(targets, encoding='latin-1'))
tset = set(tcount)
covered = set(l.rstrip('\n') for l in open(words, encoding='latin-1')) & tset
print('#targets\t%d distinct\t%d hashes' % (len(tset), sum(tcount.values())))
ids = {}
wt = {}
cov = {}
for l in open(log, encoding='latin-1'):
    l = l.rstrip('\n')
    w, rest = l.split(':', 1)
    rule, res = rest.rsplit(':', 1)
    if res in covered:
        continue
    i = ids.setdefault(res, len(ids)); wt[i] = tcount[res]
    cov.setdefault(rule, set()).add(i)
covered_ids = set()
W = lambda S: sum(wt[i] for i in S)
heap = [(-W(s), r) for r, s in cov.items()]
heapq.heapify(heap)
total = sum(tcount[t] for t in covered)
print('#bare\t%d' % total)
k = 0
while heap and k < n:
    g, r = heapq.heappop(heap)
    gain = W(cov[r] - covered_ids)
    if heap and gain < -heap[0][0]:
        heapq.heappush(heap, (-gain, r)); continue
    if gain == 0:
        break
    covered_ids |= cov[r]; total += gain; k += 1
    print('%d\t%d\t%s' % (gain, total, r))
