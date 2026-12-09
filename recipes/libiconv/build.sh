PKG_CODE="SSTliconv"
VERSION="1.19"
URL="https://ftpmirror.gnu.org/gnu/libiconv/libiconv-1.19.tar.gz"
SHA256="88dd96a8c0464eca144fc791ae60cd31cd8ee78321e67397e25fc095c4a19aa6"

build_libiconv() {
    banner "Building: libiconv ${VERSION}"
    local dest="${STAGING}/libiconv"
    rm -rf "$dest" "${WORK}/libiconv-${VERSION}"

    download "${URL}" "${SOURCES}/libiconv-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/libiconv-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/libiconv-${VERSION}.tar.gz"

    # Skip the iconv command-line tool: its install-time relink omits
    # -lsolcompat, so strerror_r (libsolcompat-provided) is unresolved and
    # `make install` aborts BEFORE installing iconv.h.  Without iconv.h in
    # the SST sysroot, glib's gconvert.c fails with "GNU libiconv in use
    # but included iconv.h not from libiconv" because it falls back to the
    # Solaris 7 system iconv.h.
    #
    # Patch the top-level Makefile.in to drop `cd src && $(MAKE) install`
    # from the `install` and `install-strip` targets — `cd lib` already
    # installs the .so, and the trailing `$(INSTALL_DATA) iconv.h.inst`
    # then runs and the header reaches the staging dir.
    sed -i '/^install : /,/^$/{ /cd src && $(MAKE) install/d; }' \
        "${WORK}/libiconv-${VERSION}/Makefile.in"
    sed -i '/^install-strip : /,/^$/{ /cd src && $(MAKE) install-strip/d; }' \
        "${WORK}/libiconv-${VERSION}/Makefile.in"

    std_cross_build libiconv "${WORK}/libiconv-${VERSION}" "$dest" \
        --disable-nls \
        --enable-extra-encodings \
        --disable-static

    # Stage for downstream (gettext, git need libiconv)
    cp -rP "${dest}${PREFIX}/lib"/libiconv.* \
           "${dest}${PREFIX}/lib"/libcharset.* \
           "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r "${dest}${PREFIX}/include"/* \
          "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/libiconv"
}
