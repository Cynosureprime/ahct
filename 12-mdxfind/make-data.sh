#!/bin/sh
# make-data.sh -- the inputs of the mdxfind chapter: the book's invented hash lists (../lists),
# and intro.txt, intro.salt and intro.pass for the many-types figure.
cp -p "$(dirname "$0")/../lists/"* . || exit 1
printf 'K&t\nUbMot\n01\n10\n' > intro.salt
printf 'password01\npassword\n' > intro.pass
python3 - <<'PY'
from hashlib import md5
m = lambda s: md5(s.encode()).hexdigest()
# hashcat modes 0 (and 10, whose salt 01 gives the same hash), 2611, 2811 and 20
h = [m('password01'), m(m('password01') + 'K&t'), m(m('UbMot') + m('password')), m('10' + 'password')]
open('intro.txt', 'w').write(''.join(x + '\n' for x in h))
PY
