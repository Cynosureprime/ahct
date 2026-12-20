#!/bin/sh
# make-data.sh -- chapter 3 runs on list1.txt: MD5 of the 1,000 words of words.dic
cp ../../lists/list1.txt .
# the book's runs had words.dic's line count cached already: count it once here
mdxfind -m e1 -f list1.txt words.dic >/dev/null 2>&1
