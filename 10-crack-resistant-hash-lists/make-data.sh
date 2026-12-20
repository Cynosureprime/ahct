#!/bin/sh
# make-data.sh -- regenerate the examples of chapter "Crack-resistant hash lists" in the
# current directory.  All synthetic; plaintexts come from ../words.dic.  Output is generated;
# never check it into RCS.
python3 "$(dirname "$0")/gen.py"
