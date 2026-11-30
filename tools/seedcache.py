# seedcache.py <examples dir> <modcache dir>
# Copy every package under <examples dir>/gno.land into gno's module cache and
# write the marker gno checks first, so `gno test` and `gno lint` use these
# packages instead of downloading the live chain's copies over RPC. CI seeds the
# cache from gnolang/gno at the pinned tag so its results do not drift.
# A marker is named by the package address: bech32 "g" of sha256("pkgPath:" + path)[:20].
import hashlib, os, shutil, sys

CHARSET = "qpzry9x8gf2tvdw0s3jn54khce6mua7l"

def polymod(values):
    gen = [0x3B6A57B2, 0x26508E6D, 0x1EA119FA, 0x3D4233DD, 0x2A1462B3]
    chk = 1
    for v in values:
        top = chk >> 25
        chk = (chk & 0x1FFFFFF) << 5 ^ v
        for i in range(5):
            chk ^= gen[i] if (top >> i) & 1 else 0
    return chk

def bech32(hrp, data):
    bits, acc, out = 0, 0, []
    for b in data:
        acc, bits = (acc << 8) | b, bits + 8
        while bits >= 5:
            bits -= 5
            out.append((acc >> bits) & 31)
    if bits:
        out.append((acc << (5 - bits)) & 31)
    hrpx = [ord(c) >> 5 for c in hrp] + [0] + [ord(c) & 31 for c in hrp]
    pm = polymod(hrpx + out + [0] * 6) ^ 1
    return hrp + "1" + "".join(CHARSET[d] for d in out + [(pm >> 5 * (5 - i)) & 31 for i in range(6)])

def pkg_addr(path):
    return bech32("g", hashlib.sha256(("pkgPath:" + path).encode()).digest()[:20])

examples, cache = sys.argv[1], sys.argv[2]
os.makedirs(os.path.join(cache, ".markers"), exist_ok=True)
n = 0
for root, dirs, files in os.walk(os.path.join(examples, "gno.land")):
    if "gnomod.toml" in files:
        path = os.path.relpath(root, examples)
        shutil.copytree(root, os.path.join(cache, path), dirs_exist_ok=True)
        open(os.path.join(cache, ".markers", pkg_addr(path)), "w").close()
        n += 1
print(f"seeded {n} packages")
