#!/bin/sh
# make-data.sh -- the inputs of the mdsplit chapter: the book's invented hash lists (../lists),
# found.txt, and one subdirectory for each example that starts from a state the text describes
# (named in the file "dirs").
set -e
cp -p "$(dirname "$0")/../lists/"* .
printf 'a1e1c88c94d88c30d5d019c42ea5f187:sugar42\n' > found.txt
# hashmob naming: a list of two hashes and one solution, from a run or from mdxfind
mkdir hashmob hashmob2
printf 'd11133730574366d9baa6b1de2189891\na1e1c88c94d88c30d5d019c42ea5f187\n' | tee hashmob/list.555.txt > hashmob2/list.555.txt
printf 'd11133730574366d9baa6b1de2189891:monika\n' > hashmob/foo.res
printf 'MD5x02 d11133730574366d9baa6b1de2189891:monika\n' > hashmob2/mdx.res
# an MD5x02 solution filed as MD5x03, and the hashcat output it came from
mkdir refile refile2
printf 'd11133730574366d9baa6b1de2189891:monika\n' | tee refile/list7.MD5x03 refile2/list7.MD5x03 > refile2/temp.3500.out
# a solution cut short, filed as MD5x01 with the list's other hashes left in list7.txt
mkdir invalid
printf '5f4dcc3b5aa765d61d8327deb882cf99:passwor\n' | tee invalid/list7.MD5x01 > invalid/bad.solves
printf 'd11133730574366d9baa6b1de2189891\n' > invalid/list7.txt
# a list whose last hash has a solution with no type: the state after the first run
mkdir untyped
printf 'a1e1c88c94d88c30d5d019c42ea5f187\n' > untyped/list7.txt
cp found.txt untyped/
