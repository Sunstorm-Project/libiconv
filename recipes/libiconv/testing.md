# Solaris 7 SPARC testing

- Verify the libiconv 1.19 source archive against the recipe's SHA-256. The archive was authenticated with GNU's detached signature and keyring.
- Install the SVR4 package into a clean Solaris 7 SPARC package root with libsolcompat installed. Run `pkgchk SSTliconv`. The clean install and package integrity check passed under QEMU.
- Run `ldd -r` on a linked consumer. The Sunstorm SDL2 build resolved `libiconv.so.2` in `/opt/sst/lib` with no missing symbols in the Solaris 7 guest.
