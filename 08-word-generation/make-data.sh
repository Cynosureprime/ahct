#!/bin/sh
# make-data.sh -- the inputs chapter 8 uses without making them in a figure.
for s in make-slider.sh make-media.sh make-utf8.sh; do sh ./$s >/dev/null || exit 1; done
# left.hash: target.hash without what the emoji section's earlier runs solve, and left2.hash:
# left.hash without what the wider mask then solves.  They are made in pre/ from the commands
# of the figures.  The two bare emoji masks of the book ("$E$E$E", "$E$E$E$E") are a keyspace
# sweep, not run here: between them they solve exactly the 150 emoji-only passwords, so those
# are taken from truth.txt instead.
mkdir pre && cp words.dic make-emoji.sh pre/ && cd pre || exit 1
sh ./make-emoji.sh
LC_ALL=C sed $'s/\xef\xb8\x8f$//' top.txt > plain.txt
printf '%s\n' 👍 🙏 👏 💪 👌 👉 🤦 🤷 > hands.txt
for t in 🏻 🏼 🏽 🏾 🏿; do sed "s/\$/$t/" hands.txt; done > toned.txt
awk '{print $0 $0; print $0 $0 $0}' top.txt plain.txt > repeat.txt
cat top.txt plain.txt toned.txt repeat.txt > k.all
rling k.all keys.txt 2>/dev/null
sed 's/.*/^"&"/' keys.txt > emoji.rule
sed 's/.*/c $"&"/' keys.txt >> emoji.rule
{
    mdxfind -m e1 -f target.hash -k keys.txt words.dic
    mdxfind -m e1 -f target.hash -n '?d?{1,3}' -k keys.txt words.dic
    mdxfind -m e1 -f target.hash -8 -r emoji.rule words.dic
    mdxfind -m e1 -f target.hash -n '?[\xE2]?[\x98\x99]?[\x80-\xBF]' words.dic
} 2>/dev/null | awk '{print $2}' | cut -d: -f1 > solved.hex
python3 - <<'PY'
import hashlib
for l in open('truth.txt', encoding='utf-8'):
    c, p = l.rstrip('\n').split(':', 1)
    if c == 'emoji-only':
        open('solved.hex', 'a').write(hashlib.md5(p.encode()).hexdigest() + '\n')
PY
rling target.hash ../left.hash solved.hex 2>/dev/null
W=$'\xF0\x9F''?[\x8C-\x9B]?[\x80-\xBF]'
printf ':\nc\n' > case.rule
{
    mdxfind -m e1 -f ../left.hash -r case.rule -n "$W" words.dic
    mdxfind -m e1 -f ../left.hash -N "$W" words.dic
    mdxfind -m e1 -f ../left.hash -n "?d?{1,3}$W" words.dic
} 2>/dev/null | awk '{print $2}' | cut -d: -f1 > wide.hex
rling ../left.hash ../left2.hash wide.hex 2>/dev/null
echo "make-data.sh: left.hash $(wc -l < ../left.hash), left2.hash $(wc -l < ../left2.hash)" >&2
