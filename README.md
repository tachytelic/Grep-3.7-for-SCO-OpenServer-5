# GNU grep 3.7 for SCO OpenServer 5

A working build of [GNU grep 3.7](https://www.gnu.org/software/grep/)
(August 2021) for **SCO OpenServer 5.0.7**. Installed as `ggrep`,
`gegrep`, `gfgrep` so it doesn't shadow SCO's stock `/bin/grep`.

```
$ ggrep --version
grep (GNU grep) 3.7

$ ggrep -E 'an|ch' fruits.txt        # extended regex
$ ggrep -rA2 PATH /etc/default       # recursive, with 2 lines after-context
$ ggrep --color=auto pattern *.c     # coloured matches
$ ggrep -c '^[a-z]' words.txt        # count matching lines
```

## Why?

SCO's `/bin/grep` is the original SVR4 grep — no `-E` / `-F` / `-r`,
no `-A`/`-B` context, no `--color`, no `--include`/`--exclude`. Most
shell idioms you reach for (`grep -rE`, `grep --color`, etc.) just
don't exist. GNU grep is the universal Unix tool that nobody actually
notices is GNU until they're somewhere it isn't.

## Install

> **Fresh SCO box?** Install [curl with TLS](https://github.com/tachytelic/curl-7.88.1-for-SCO-OpenServer-5)
> first.

```sh
# On the SCO box:
/usr/local/bin/curl -LO https://github.com/tachytelic/Grep-3.7-for-SCO-OpenServer-5/releases/download/v1.0.0/grep-3.7-sco.tar.gz
gtar xzf grep-3.7-sco.tar.gz
mv install /usr/local/grep-3.7
export PATH=/usr/local/grep-3.7/bin:$PATH
```

To use `grep` instead of `ggrep`, alias it in `~/.profile`:

```sh
alias grep='ggrep --color=auto'
alias egrep='gegrep --color=auto'
alias fgrep='gfgrep --color=auto'
```

## Building from source

```sh
cd grep-sco
./build.sh
```

Or with a non-default GCC:

```sh
GCC=/path/to/gcc-3.4 ./build.sh
```

### What the patches do

`patches/grep-3.7-sco.patch` is a 22-line diff with two hunks in
gnulib:

1. **`lib/unistd.in.h`** — skip gnulib's `gethostname` redeclaration.
   Gnulib uses POSIX-2001 `size_t len`; SCO has the older SVR4
   `int len`. Just defer to SCO's native declaration.
2. **`lib/getprogname.c`** — replace the `#error` for unrecognised OSes
   with a `return "?"` fallback. (Same patch as we used for tar 1.34
   and coreutils 8.32.)

The build script also passes `--program-prefix=g` and
`--disable-nls --disable-perl-regexp`. PCRE isn't on SCO; the basic and
extended regex engines are still fully functional.

## Repository layout

```
patches/
  grep-3.7-sco.patch          22 lines, 2 hunks
build.sh                      Native-build script (run on SCO)
LICENSE                       MIT (covers patch + build script)
README.md                     This file
```

The prebuilt 150 KB tarball ships via the
**[Releases](../../releases)** page.

## License

GNU grep is © Free Software Foundation, distributed under
[GPLv3+](https://www.gnu.org/licenses/gpl-3.0.html). The prebuilt
binary is unmodified upstream grep 3.7 with the patches in this repo
applied. The patches and build script are released under MIT.

## See also

- [curl-7.88.1 for SCO](https://github.com/tachytelic/curl-7.88.1-for-SCO-OpenServer-5)
  — the natural first install on a fresh SCO box.
- [GNU coreutils 8.32 for SCO](https://github.com/tachytelic/Coreutils-8.32-for-SCO-OpenServer-5),
  [GNU findutils 4.8 for SCO](https://github.com/tachytelic/Findutils-4.8.0-for-SCO-OpenServer-5),
  [GNU gawk 5.1.1 for SCO](https://github.com/tachytelic/Gawk-5.1.1-for-SCO-OpenServer-5)
  — sibling text/file-processing builds, all using the same `g`
  prefix convention.
- [More SCO OpenServer 5 binaries](https://scoexpert.com/guides/sco-openserver-5-binaries/)
  — the hub.
