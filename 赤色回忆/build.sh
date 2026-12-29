#!/bin/bash

chmod 777 赤色回忆.txt 2>/dev/null || true
rm -f 赤色回忆.txt 赤色回忆.partial

LC_ALL=C ls -1 *.txt | LC_ALL=C sort -V | while IFS= read -r i; do
    [ -f "$i" ] || continue
    case "$i" in
        赤色回忆*.txt) continue ;;
    esac
    echo >> 赤色回忆.partial
    echo "$i" >> 赤色回忆.partial
    cat "$i" >> 赤色回忆.partial
done

mv 赤色回忆.partial 赤色回忆.txt
chmod 444 赤色回忆.txt

tr -d "\r\n" < 赤色回忆.txt | sed 's/\s//g' | wc -m
