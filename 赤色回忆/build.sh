#!/bin/bash

NO_PUSH=0
if [ "$1" = "--no-push" ]; then
    NO_PUSH=1
fi

FULL_OUT="赤色回忆.txt"
PRINT_OUT="赤色回忆.印刷版.txt"
BOOK_OUT="寄往三角路的信.txt"

chmod 777 "$FULL_OUT" "$PRINT_OUT" "$BOOK_OUT" 2>/dev/null || true
rm -f "$FULL_OUT" "$PRINT_OUT" "$BOOK_OUT" "$FULL_OUT.partial" "$PRINT_OUT.partial"

append_file() {
    local src="$1"
    local dst="$2"
    if [ -s "$dst" ]; then
        echo >> "$dst"
    fi
    cat "$src" >> "$dst"
    if [ -n "$(tail -c 1 "$src")" ]; then
        echo >> "$dst"
    fi
}

LC_ALL=C ls -1 *.txt | LC_ALL=C sort -V | while IFS= read -r i; do
    [ -f "$i" ] || continue
    case "$i" in
        赤色回忆*.txt|寄往三角路的信*.txt) continue ;;
    esac

    append_file "$i" "$FULL_OUT.partial"

    if printf '%s\n' "$i" | LC_ALL=C grep -Eq '^[A-Z]{2}\.'; then
        append_file "$i" "$PRINT_OUT.partial"
    fi
done

mv "$FULL_OUT.partial" "$FULL_OUT"
mv "$PRINT_OUT.partial" "$PRINT_OUT"
cp "$PRINT_OUT" "$BOOK_OUT"
chmod 444 "$FULL_OUT" "$PRINT_OUT" "$BOOK_OUT"

printf '%s: %s\n' "$FULL_OUT" "$(tr -d '\r\n' < "$FULL_OUT" | sed 's/\s//g' | wc -m)"
printf '%s: %s\n' "$PRINT_OUT" "$(tr -d '\r\n' < "$PRINT_OUT" | sed 's/\s//g' | wc -m)"
printf '%s: %s\n' "$BOOK_OUT" "$(tr -d '\r\n' < "$BOOK_OUT" | sed 's/\s//g' | wc -m)"

git add "$FULL_OUT" "$PRINT_OUT" "$BOOK_OUT"
if ! git diff --cached --quiet; then
    git commit -m "Update $FULL_OUT $PRINT_OUT $BOOK_OUT"
fi
if [ "$NO_PUSH" -eq 0 ]; then
    git push
fi
