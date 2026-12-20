#!/bin/sh
# make-data.sh -- link the RULEOPS programs into the current directory.  RULEOPS is not part of
# this book: clone it (see the chapter) and set RULEOPS to the clone, default ~/src/RULEOPS.
r=${RULEOPS:-$HOME/src/RULEOPS}
[ -f "$r/programs/minimizer.py" ] || { echo "make-data.sh: no RULEOPS clone at $r (set RULEOPS)" >&2; exit 1; }
ln -s "$r/programs" programs
