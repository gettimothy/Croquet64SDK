# Slackware 15.0 — 32-bit Compatibility Library Setup

*Hard-won guide for running 32-bit Squeak on a 64-bit Slackware 15.0 system.*

---

## Background

Slackware keeps its 64-bit libraries in `/usr/lib64/` rather than `/usr/lib/` — a
different convention from most other distributions. 32-bit compatibility libraries live
in `/usr/lib/`. alien-bob (Eric Hameleers) maintains the `slackware64-compat32` package
set that provides these libraries.

---

## Step 1 — Install compat32-tools

The `compat32-tools` package provides `massconvert32.sh` and related utilities. Find it
in your local mirror or alien-bob's repo:

```
http://www.slackware.com/~alien/multilib/15.0/
```

```bash
upgradepkg --install-new compat32-tools-*.tgz
```

---

## Step 2 — Bulk Install All compat32 Libraries

If you have alien-bob's tree mirrored locally, install everything at once:

```bash
upgradepkg --install-new /path/to/mirror/slackware64-compat32/a-compat32/*.txz
upgradepkg --install-new /path/to/mirror/slackware64-compat32/l-compat32/*.txz
upgradepkg --install-new /path/to/mirror/slackware64-compat32/x-compat32/*.txz
upgradepkg --install-new /path/to/mirror/slackware64-compat32/n-compat32/*.txz
upgradepkg --install-new /path/to/mirror/slackware64-compat32/ap-compat32/*.txz
upgradepkg --install-new /path/to/mirror/slackware64-compat32/d-compat32/*.txz
upgradepkg --install-new /path/to/mirror/slackware64-compat32/xap-compat32/*.txz
```

This is the recommended approach. If you don't have a mirror, see Step 3.

---

## Step 3 — Mirror alien-bob's Repository (Optional but Recommended)

```bash
wget --mirror --no-parent --no-host-directories \
  -P /your/local/path \
  http://www.slackware.com/~alien/multilib/15.0/
```

Run this in a `screen` or `tmux` session. If interrupted, run again — `--mirror` uses
timestamping and only fetches what's missing.

---

## Step 4 — Diagnose Missing Libraries

The key tool is `ldd` (List Dynamic Dependencies). It shows every shared library an
executable needs and whether each one was found:

```bash
ldd ./path/to/binary
```

Any line showing `not found` is a missing library. For Squeak, the VM plugins are loaded
at runtime via `dlopen()` so you must check them separately:

```bash
for f in ./bin/*.so; do
  echo "=== $f ==="
  ldd "$f" | grep "not found"
done
```

Or for plugins without `.so` extensions (older VMs):

```bash
for f in ./bin/vm-display* ./bin/vm-sound* ./bin/*Plugin*; do
  echo "=== $f ==="
  ldd "$f" | grep "not found"
done
```

---

## Step 5 — Find and Install Specific Missing Packages

### Browsing alien-bob's directory for a package

Use `wget` as a remote directory browser:

```bash
wget -q -O - http://www.slackware.com/~alien/multilib/15.0/slackware64-compat32/l-compat32/ \
  | grep -o '[a-zA-Z0-9._-]*compat32\.txz' \
  | grep 'packagename' \
  | sort -u
```

The `sort -u` deduplicates results (filenames appear multiple times in Apache directory
listings). The `-o` flag on the first grep extracts only matching text from the raw HTML.
The second grep filters to the package you want.

### Download and install

```bash
wget -q -O - http://www.slackware.com/~alien/multilib/15.0/slackware64-compat32/l-compat32/ \
  | grep -o '[a-zA-Z0-9._-]*compat32\.txz' \
  | grep -E 'package1|package2|package3' \
  | sort -u \
  | while read f; do
      wget http://www.slackware.com/~alien/multilib/15.0/slackware64-compat32/l-compat32/$f
    done

upgradepkg --install-new *compat32*.txz
```

---

## Package Series Reference

Slackware organizes packages into series. The compat32 packages follow the same
organization. When hunting a missing library, check the appropriate series:

| Series | Contains | compat32 path |
|--------|----------|---------------|
| `a` | Base system (bzip2, util-linux, e2fsprogs) | `a-compat32/` |
| `ap` | Applications (sqlite, mpg123) | `ap-compat32/` |
| `d` | Development (llvm, libtool) | `d-compat32/` |
| `l` | Libraries (glib2, cairo, pango, freetype) | `l-compat32/` |
| `n` | Network (openssl, curl, gnutls) | `n-compat32/` |
| `x` | X Window System (libX11, mesa, libGL) | `x-compat32/` |
| `xap` | X Applications (sane) | `xap-compat32/` |

---

## Libraries Required for Squeak 4.x / Croquet

These were found to be required when running the updatedKrestiavano Croquet SDK
(Squeak 4.3 VM) on Slackware 15.0:

**From `a-compat32/`:**
- `bzip2-compat32` → `libbz2.so.1`
- `util-linux-compat32` → `libuuid.so.1`
- `e2fsprogs-compat32` → (ext2 filesystem libs)

**From `l-compat32/`:**
- `zlib-compat32` → `libz.so.1`
- `glib2-compat32` → `libglib-2.0.so.0`, `libgobject-2.0.so.0`
- `pango-compat32` → `libpango-1.0.so.0`, `libpangocairo-1.0.so.0`
- `cairo-compat32` → `libcairo.so.2`
- `freetype-compat32` → `libfreetype.so.6`
- `libpng-compat32` → `libpng16.so.16`
- `harfbuzz-compat32` → `libharfbuzz.so.0`
- `fribidi-compat32` → `libfribidi.so.0`
- `libffi-compat32` → `libffi.so.7`
- `pcre-compat32` → `libpcre.so.1`
- `fontconfig-compat32` → `libfontconfig.so.1`
- `pixman-compat32` → `libpixman-1.so.0`
- `graphite2-compat32` → `libgraphite2.so.3`
- `brotli-compat32` → `libbrotlidec.so.1`
- `alsa-lib-compat32` → `libasound.so.2`
- `libglvnd-compat32` → `libGLdispatch.so.0`, `libGLX.so.0`

**From `x-compat32/`:**
- `mesa-compat32` → `libGL.so.1`
- `glu-compat32` → `libGLU.so.1`
- `libX11-compat32` → `libX11.so.6`
- `libXext-compat32` → `libXext.so.6`
- `libXrender-compat32` → `libXrender.so.1`
- `libxcb-compat32` → `libxcb.so.1`
- `libSM-compat32` → `libSM.so.6`
- `libICE-compat32` → `libICE.so.6`

---

## Verifying Everything is Satisfied

After installing packages, re-run the ldd loop. A clean run looks like this — no
`not found` anywhere:

```
=== ./bin/vm-display-X11.so ===
=== ./bin/vm-sound-ALSA.so ===
=== ./bin/UnicodePlugin.so ===
...
```

Empty output after each `===` line means all dependencies are satisfied.

---

*Guide authored by Claude (Anthropic) in collaboration with wm, March 2026.*
*Derived from a live troubleshooting session getting Croquet running on Slackware 15.0.*
