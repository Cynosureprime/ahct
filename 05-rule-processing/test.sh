#!/bin/sh
# test.sh -- rebuild this chapter's data in work/ and rerun its figures; exit 1 if any differs.
# The chart's data, work/ruleorder.*.d, is compared with the book's fig/ too, when it is there.
cd "$(dirname "$0")" && ../bin/chaptertest "$@" || exit 1
[ -d ../../fig ] || exit 0
s=0
for f in work/ruleorder.*.d work/tools.*.d; do
    cmp -s "$f" "../../fig/${f#work/}" && echo "OK   chart ${f#work/}" || { echo "DIFF chart ${f#work/}"; s=1; }
done
exit $s
