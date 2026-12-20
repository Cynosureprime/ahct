#!/bin/sh
# make-data.sh -- write the input files of the procrule chapter into the current directory.
# All invented; words.dic is the book's list (copied in by test.sh).  Deterministic.
set -e
cat > gen.sh <<'GEN'
#!/bin/sh
for s in '!' '@' '#' '$' '%' '&' '*' '?' '.' '-'; do
  for a in 0 1 2 3 4 5 6 7 8 9; do
    for b in 0 1 2 3 4 5 6 7 8 9; do
      echo "c \$$a \$$b \$$s"
    done
  done
done
GEN
chmod +x gen.sh
# t1.txt: MD5 of six candidates the rules make, the word "password" itself, and one no rule makes
for p in 'Password12!' 'Method07#' 'Frodo199?' 'Monika88@' 'Henti42.' 'Bignuts00-' 'password' 'Method2026'; do
    printf '%s' "$p" | openssl md5 -r | cut -d' ' -f1
done > t1.txt
printf '$1\n' > a.rule
printf 'alice@example.com\nbob.smith@example.org\nmonkey\n' > em.txt
printf 'c\nu\n$1\nc $1\n$1 $2 $3\nr\nso0\nT0\n' > m.rule
printf 'Monkey\nMONIKA\nmonkey1\nPassword1\nturtle123\nkişi1\nDragon\n' > solved.txt
printf 'monkey\na\nsunshine\n' > au.txt
printf 'l\n]\n<7 $1\nc\n' > au.rule
printf 'kişi\nçiçek\nmonkey\n' > tr.txt
# discovery: 200 words and kişi, through six known rules, every third result kept
head -200 words.dic > base.txt
echo kişi >> base.txt
printf 'c $1\n$1 $2 $3\nsa@\n$2 $0 $2 $6\n^1\nu\n' > truth.rule
procrule -q -x -t 1 -r truth.rule base.txt 2>/dev/null | awk 'NR % 3 == 0' > targets.txt
printf 'KI\305\237I\nsunshine\n' > t2.txt
printf 'kişi\nsunshine1\n' > b2.txt
printf 'T!\nW$Z\n$1\n' > bad.rule
printf 'c\n$1 $2 $3\nsa@\nr\n' > b.rule
