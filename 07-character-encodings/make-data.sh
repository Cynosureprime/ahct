#!/bin/sh
# make-data.sh -- the inputs of the chapter that the book describes but does not build:
# mix.txt, cyr.dic and de.dic (make-mix.sh) and page.txt (make-page.sh), all invented.
d=$(dirname "$0")
"$d/make-mix.sh" && "$d/make-page.sh"
