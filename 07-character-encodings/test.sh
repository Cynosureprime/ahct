#!/bin/sh
# test.sh -- rebuild this chapter's data in work/ and rerun its figures; exit 1 if any differs.
cd "$(dirname "$0")" && exec ../bin/chaptertest "$@"
