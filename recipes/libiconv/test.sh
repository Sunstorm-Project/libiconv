#!/bin/sh
# libiconv/test.sh — runs on the Solaris 7 VM after pkgadd of SSTicnv.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"

LIB=${SST_PREFIX}/lib/libiconv.so
HEADER=${SST_PREFIX}/include/iconv.h
ICONV=${SST_PREFIX}/bin/iconv

[ -f "$LIB"    ] || { echo "FAIL: $LIB not found"; exit 1; }
[ -f "$HEADER" ] || { echo "FAIL: $HEADER not found"; exit 1; }
file "$LIB" | grep -qi sparc \
    || { echo "FAIL: $LIB is not SPARC ELF"; exit 1; }

# The iconv binary can round-trip a UTF-8 string through ISO-8859-1.
if [ -x "$ICONV" ]; then
    file "$ICONV" | grep -qi sparc \
        || { echo "FAIL: $ICONV is not SPARC ELF"; exit 1; }
    $ICONV --version 2>&1 | head -1 || true

    # Round-trip: UTF-8 → ISO-8859-1 → UTF-8 (pure-ASCII payload)
    result=$(printf "hello world\n" | $ICONV -f UTF-8 -t ISO-8859-1 | $ICONV -f ISO-8859-1 -t UTF-8)
    [ "$result" = "hello world" ] \
        || { echo "FAIL: round-trip iconv mangled the string: '$result'"; exit 1; }
fi

inspect() {
    if command -v nm >/dev/null 2>&1; then
        nm -D "$1" 2>/dev/null || nm "$1" 2>/dev/null
    elif [ -x ${SST_PREFIX}/bin/nm ]; then
        ${SST_PREFIX}/bin/nm "$1" 2>/dev/null
    else
        strings "$1"
    fi
}

# libiconv namespace — libiconv_open / libiconv / libiconv_close
# (these override the libc iconv_* symbols when LD_LIBRARY_PATH points
# to ${SST_PREFIX}/lib, otherwise they link against libc's iconv).
for sym in libiconv_open libiconv libiconv_close; do
    if ! inspect "$LIB" | grep -q "$sym"; then
        echo "FAIL: libiconv.so missing symbol $sym"
        exit 1
    fi
done

echo "PASS: libiconv library + round-trip smoke test"
