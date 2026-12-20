#!/bin/sh
# make-data.sh -- the inputs of the mdindex chapter: the book's invented hash lists (../lists),
# new.dic, and in rewritten/ an index whose second source has since been rewritten.
set -e
cp -p "$(dirname "$0")/../lists/"* .
printf 'method19\nsugar42\n' > new.dic
mkdir rewritten
cp words.dic new.dic rewritten/
(cd rewritten && mdindex -d db build words.dic && mdindex -d db update new.dic) >/dev/null 2>&1
printf 'sugar42\nmethod19\n' > rewritten/new.dic
# the index and the list as they are before mdsplit files the solved hashes out of list7.txt
mkdir verify
cp words.dic list7.txt verify/
(cd verify && mdindex -d db build words.dic) >/dev/null 2>&1
