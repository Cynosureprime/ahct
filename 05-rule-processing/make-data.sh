#!/bin/sh
# make-data.sh -- chapter 5's invented data, in work/.
#   email.py   400 addresses at four domains from words.dic, and 400 MD5 hashes made from them
#              (section "Email addresses")
#   gen.py     the four sites of rulestest, and broad.rule (section "Testing a rule set");
#              ranked.rule is broad.rule ranked on site 1's first half, as rulestest/run.sh does
# The sections on measuring and learning rules use the solved Myspace list: no data here.
d=$(cd "$(dirname "$0")" && pwd)
python3 "$d/email.py" || exit 1
python3 "$d/gen.py" || exit 1
procrule -q -r broad.rule -m site1.train -l s1.log words.dic >/dev/null 2>&1
python3 "$d/greedy.py" s1.log words.dic site1.train 1000 | grep -v '^#' | cut -f3 > ranked.rule
# the chart in section "Fit and held-out": ruleorder.*.d, as the book's fig/ holds them
for f in ranked broad; do
    for t in site1:site1.test site2:site2.txt; do
        procrule -q -t 1 -r $f.rule -m ${t#*:} -l $f.${t%%:*}.log words.dic >/dev/null 2>&1
        python3 "$d/curve.py" $f.rule $f.${t%%:*}.log words.dic ${t#*:} 5 > ruleorder.$f.${t%%:*}.d || exit 1
    done
done
# the chart in chapter "RuleOptimizer-CUDA": greedy.py's ranked.rule beside the two tools' selections
# from broad.rule, made on a GTX 1080 from words.dic and site 1's first half (sort -u for the targets):
#   ruleops.rule  RULEOPS eb0a83d: run_ranker.py rank -w words.dic -r broad.rule -c site1.train -k 756,
#                 then postprocess -f rank_optimized.rule -w words.dic -k site1.train -c 756
#   ruleopt.rule  RuleOptimizer-CUDA 46cc086 with its PR #3 (-arch=sm_61): score words.dic site1.uniq -r broad.rule,
#                 sort -rn, optimize, format
for f in ranked ruleops ruleopt; do
    for t in site1:site1.test site2:site2.txt; do
        procrule -q -t 1 -r $f.rule -m ${t#*:} -l $f.${t%%:*}.log words.dic >/dev/null 2>&1
        python3 "$d/curve.py" $f.rule $f.${t%%:*}.log words.dic ${t#*:} 10 > tools.$f.${t%%:*}.d || exit 1
    done
done
