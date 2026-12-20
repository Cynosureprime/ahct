#!/bin/sh
# make-data.sh -- regenerate the examples of chapter "Correlation and cost".
# All synthetic; plaintexts come from ../words.dic.  Output is generated; never check it into RCS.
#   gen.py   section "Correlation": forum.txt, shop.txt
#   gen2.py  section "Fast and slow hashes": oldsite.txt, newsite.txt
#   gen3.py  section "Length limits": oldunix.txt, newweb.txt
#   gen4.py  section "Generated passwords and salts": gen.txt, pepper.txt
#   gen5.py  section "Running slow hashes": slow.txt, a.rule, b.rule
d=$(dirname "$0")
python3 "$d/gen.py" && python3 "$d/gen2.py" && python3 "$d/gen3.py" && python3 "$d/gen4.py" && python3 "$d/gen5.py"
