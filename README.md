# Advanced Hash Cracking Techniques: the examples

<p align="right">
<a href="https://books2read.com/u/9xpwMJ"><img src="cover.jpg" alt="Cover of Advanced Hash Cracking Techniques, by Waffle" width="240"></a>
<a href="https://books2read.com/u/N1rv5x"><img src="cover-pl.jpg" alt="Okładka: Zaawansowane techniki łamania skrótów, Waffle" width="240"></a>
</p>

> **Available for pre-order: [*Advanced Hash Cracking Techniques*](https://books2read.com/u/9xpwMJ)** -- worked examples of identifying and recovering real-world hashes with mdxfind, hashpipe and procrule.
>
> **Wydanie polskie:** [*Zaawansowane techniki łamania skrótów*](https://books2read.com/u/N1rv5x)

Every figure in the book that shows a command and its output can be rerun from this
repository.  Each example uses invented data, and a script runs it against the real tools and
compares the output with the page, so the output you see in the book is the output you will get.

A sample of the book is here too: [Advanced-Hash-Cracking-Techniques-excerpt.pdf](Advanced-Hash-Cracking-Techniques-excerpt.pdf),
with chapters 1, 11 to 23 and 25 to 26 in full, and the first two pages of chapters 2 to 10 and 24.  Its pages
keep their numbers in the full book.  Each version is also kept as a
[release](https://github.com/Cynosureprime/ahct/releases), the current one being
[Excerpt, 2026-12-20](https://github.com/Cynosureprime/ahct/releases/tag/excerpt-2026-12-20).

## Layout

Each chapter has a directory, `NN-name`, holding:

| File | Contents |
|---|---|
| `figures.txt` | the chapter's figures, taken from the book's source; not edited by hand |
| `test.sh` | rebuilds `work/` and reruns the figures there, comparing each with the book |
| `make-data.sh` | writes the chapter's inputs, all from invented data (where the chapter needs any) |
| `files/` | the files the book itself shows or runs, copied into `work/` as they are |
| `skip` | figures not run, one per line, `name \| reason` |
| `unordered` | figures whose lines arrive in a different order on every run (threads) |
| `dirs` | figures that run in a subdirectory of `work/` |

`words.dic`, the book's 1,000 words, and `lists/`, the invented hash lists of the early
chapters, are shared by every chapter.

## Running the tests

    ./testall

runs every chapter and exits 1 if any figure differs.  `cd NN-name && ./test.sh` runs one.
The tools are taken from `PATH`:

- [mdxfind](https://github.com/Cynosureprime/mdxfind), with mdsplit and emailprep
- [hashpipe](https://github.com/Cynosureprime/hashpipe), with bertillon
- [procrule](https://github.com/Cynosureprime/procrule)
- [rling](https://github.com/Cynosureprime/rling), with getpass and rehex
- [mdindex](https://github.com/Cynosureprime/mdindex)
- [hx](https://github.com/Cynosureprime/hx)
- [wlclass](https://github.com/Cynosureprime/wlclass), [chasm](https://github.com/Cynosureprime/chasm),
  [Cpcfg](https://github.com/Cynosureprime/Cpcfg) (pcfg), [slider](https://github.com/Cynosureprime/slider)
  and [uSlider](https://github.com/Cynosureprime/uSlider)

Times, rates, thread order and source line numbers change from run to run and are not
compared.  A `...` line in a figure stands for lines the book leaves out.

## What is not run

The hashcat figures, which need a GPU; the John the Ripper figures, which need John; the
brute-force mask sweeps, which belong on a GPU; the PostgreSQL re-use database; and the figures
built on public breaches (the lists of chapter 3, and the solved Myspace list of chapter 5), for
which no data is supplied: readers who have those lists can run the commands on their own copy.

## Licence

The example programs and scripts are under the MIT licence (`LICENSE`).  The excerpt PDF is
under [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/): it may be shared,
unchanged and for non-commercial purposes, with credit to Cynosure Prime.  The full book's text
is not part of this repository.

Written by Waffle.  See [CREDITS.md](CREDITS.md).
