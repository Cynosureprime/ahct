#!/bin/sh
# test.sh -- run the commands of sections "Fast and slow hashes", "Length limits" and
# "Generated passwords and salts" and "Running slow hashes" on fresh data in a scratch
# directory, and check the counts the text quotes.  Exit 1 on any mismatch.
set -e
d=$(cd "$(dirname "$0")" && pwd)
w=$(mktemp -d); trap 'rm -rf "$w"' EXIT; cd "$w"
ln -s "$d/../words.dic" .
"$d/make-data.sh"
rc=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1 $2"; else echo "FAIL $1 $2, expected $3"; rc=1; fi; }

awk -F: 'NR == FNR { md5[$1] = $2; next } ($1 in md5) { print $2 ":" md5[$1] }' \
    oldsite.txt newsite.txt > shuck.pairs
check shuck.pairs $(wc -l < shuck.pairs) 150
hashpipe -m 3200 shuck.pairs > shuck.res 2>/dev/null
check shuck.res $(wc -l < shuck.res) 110

cut -d: -f2 oldsite.txt > old.md5
printf ':\nc\n' > case.rule
mdxfind -G none -m e1 -f old.md5 -r case.rule -n '?d?d?d?d' words.dic > old1.res 2>/dev/null
mdxfind -G none -m e1 -f old.md5 -r case.rule -n '?d?d?d?d!' words.dic > old2.res 2>/dev/null
check old.found $(cat old1.res old2.res | wc -l) 356
cat old1.res old2.res | cut -d' ' -f2- > old.found
cut -d' ' -f2- shuck.res |
    awk -F: 'NR == FNR { p[$1] = substr($0, 34); next } ($2 in p) { print $1 ":" p[$2] }' old.found - \
    > shuck.plain
check shuck.plain $(hashpipe -m 25600 shuck.plain 2>/dev/null | wc -l) 110

cut -d: -f2- old.found > old.plain
sed -E 's/[0-9]{4}!?$//' old.plain | tr A-Z a-z | sort | uniq -c | sort -rn > base.count
check base.count $(wc -l < base.count) 40
check years "$(sed -E 's/.*([0-9]{4})!?$/\1/' old.plain | sort -n | sed -n '1p;$p' | tr '\n' ' ')" "1980 2010 "

awk '{ print $2 }' base.count > base.txt
{ seq 1980 2010; seq 1980 2010 | sed 's/$/!/'; } > years.txt
cut -d: -f1 shuck.res | cut -d' ' -f2 > shucked.hash
cut -d: -f2- newsite.txt | grep -v -x -F -f shucked.hash > left.bcrypt
check left.bcrypt $(wc -l < left.bcrypt) 90
mdxfind -G none -M e451 -F left.bcrypt -r case.rule -k years.txt base.txt > narrow.res 2>/dev/null
check narrow.res $(wc -l < narrow.res) 90
cut -d' ' -f2- narrow.res > narrow.plain
check narrow.verify $(hashpipe -m 25600 narrow.plain 2>/dev/null | wc -l) 90
# Length limits
cut -d: -f2 oldunix.txt > des.hash
{ seq 1900 2029; seq 1900 2029 | sed 's/$/!/'; } > years.txt
( time mdxfind -G none -m e500 -F des.hash -r case.rule -k years.txt words.dic > des.res 2> des.err ) 2> des.time
tr '\r' '\n' < des.err | grep -E 'total hash calc|hashes per second|Total hashes found'; cat des.time
check des.res $(wc -l < des.res) 180
head -3 des.res
{ cat words.dic; procrule -q -r case.rule words.dic 2>/dev/null; } > cased.txt
awk 'NR == FNR { y[++n] = $0; next } { for (i = 1; i <= n; i++) print $0 y[i] }' \
    years.txt cased.txt > cand.txt
check cand.txt $(wc -l < cand.txt) 507780
cut -d' ' -f2- des.res > des.found
awk -F: 'FILENAME == ARGV[1] { u[$2] = $1; next }
    FILENAME == ARGV[2] { h[$1] = substr($0, length($1) + 2); next }
    { print h[u[substr($0, 1, 13)]] ":" substr($0, 15) }' oldunix.txt newweb.txt des.found > prefix.txt
awk -F: 'NR == FNR { p = $NF; want[p] = want[p] " " substr($0, 1, length($0) - length(p) - 1); next }
    { k = substr($0, 1, 8); if (k in want) { m = split(want[k], hs, " ");
      for (i = 1; i <= m; i++) print hs[i] ":" $0 } }' prefix.txt cand.txt > web.pairs
check web.pairs $(wc -l < web.pairs) 29612
( time hashpipe -m 1800 web.pairs > web.res 2> web.bad ) 2> web.time; cat web.time
check web.res $(wc -l < web.res) 180
cut -d' ' -f2- web.res | cut -d: -f2- | sort > got3
cut -d: -f2- truth3.txt | sort > want3
check web.truth $(comm -23 got3 want3 | wc -l) 0
# Generated passwords and salts
head -12 gen.txt > sample.txt
mdxfind -m e511 -F sample.txt -n '?d?s' words.dic > sample.res 2>/dev/null
check sample.res $(wc -l < sample.res) 10
cut -d: -f2- sample.res | sed 's/[0-9].$//' | sort -u > seen.txt
check seen.txt "$(tr '\n' ' ' < seen.txt)" "bananas fairlane hannibal hopeless moonbeam "
mdxfind -m e511 -F gen.txt -n '?d?[!#*]' seen.txt > n1.res 2>/dev/null
check n1.res $(wc -l < n1.res) 187
cut -d' ' -f2- n1.res | cut -d: -f1 > n1.hash
grep -v -x -F -f n1.hash gen.txt > left.txt
check left.txt $(wc -l < left.txt) 123
mdxfind -m e511 -F left.txt -n '?d?[!#*]' words.dic > n2.res 2>/dev/null
check n2.res $(wc -l < n2.res) 113
check n2.words "$(cut -d: -f2- n2.res | sed 's/[0-9].$//' | sort -u | tr '\n' ' ')" "fowler versace zimmer "
head -20 words.dic > top20.txt
mdxfind -m e394 -f pepper.txt -s words.dic top20.txt > p1.res 2>/dev/null
check p1.res $(wc -l < p1.res) 14
cut -d: -f2 p1.res | sort -u > salt.txt
check salt.txt "$(cat salt.txt)" groovy
mdxfind -m e394 -f pepper.txt -s salt.txt -n '?d?{0,2}' words.dic > p2.res 2>/dev/null
check p2.res $(wc -l < p2.res) 194
# Running slow hashes.  Calculation counts vary a little with thread timing, so the
# counts are checked as an order, and only the -C count exactly.
calc() { sed -n 's/.*, \([0-9,]*\) total hash calculations/\1/p' "$1" | tr -d ,; }
slow() { n=$1; shift; mdxfind -m e450 -F slow.txt "$@" > $n.res 2> $n.err; check $n.res $(wc -l < $n.res) 30; }
cat a.rule b.rule > both.rule
{ cat words.dic; procrule -q -r both.rule words.dic 2>/dev/null; } > cand.txt
rling cand.txt cand.u 2>/dev/null
check cand.txt $(wc -l < cand.txt) 7828
check cand.u $(wc -l < cand.u) 4853
check Password1 $(grep -n -x Password1 cand.u | cut -d: -f1) 3908
printf 'c\nu\n$1\nc $1\n' > short.rule
{ cat words.dic; procrule -q -r short.rule words.dic 2>/dev/null; } | sort -u > sh.set
check short.set "$(sort cand.u | cmp - sh.set && echo same)" same
sort -u cand.txt > cand.s
slow f cand.txt; slow u cand.u; slow c -C cand.u; slow s cand.s
slow r -r both.rule words.dic; slow sh -r short.rule words.dic
check c.calc $(calc c.err) 194120
f=$(calc f.err) u=$(calc u.err) s=$(calc s.err) r=$(calc r.err) sh=$(calc sh.err)
echo "     calculations f=$f u=$u s=$s r=$r sh=$sh (text: 175917 119518 113525 91983 66398)"
check calc.order "$([ $sh -lt $r ] && [ $r -lt $s ] && [ $s -lt $u ] && [ $u -lt $f ] && echo ok)" ok
exit $rc
