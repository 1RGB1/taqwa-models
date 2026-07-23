#!/usr/bin/env python3
"""Scan all 604 hosted QCF fonts: find glyphs with AAT prop mirror-offset bits
set that are actually used by that page's data => wrong word rendered on iOS.
Writes affected.json with page -> [ {loc, line, cp, glyph, partner_glyph} ].
"""
import json
from fontTools.ttLib import TTFont

S = "/private/tmp/claude-501/-Users-ahmadragab-Developer-OneMillionDollarApp-Apps-taqwa/9f905a6b-d96a-4775-a48c-d1c5d3a99fc3/scratchpad"
REPO = "/Users/ahmadragab/Developer/OneMillionDollarApp/Apps/taqwa"

doc = json.load(open(f"{REPO}/data/qcf-pages.min.json"))
by_page = {p["p"]: p for p in doc["pages"]}

affected = {}
pages_with_mirror_props = 0

for pn in range(1, 605):
    font = TTFont(f"{S}/fonts/all/QCF_P{pn:03d}.TTF", lazy=True)
    if "prop" not in font:
        continue
    props = font["prop"].table.GlyphProperties.Properties
    order = font.getGlyphOrder()
    idx = {g: i for i, g in enumerate(order)}
    # glyphs with nonzero mirror-offset (bits 8-11, signed 4-bit)
    mirrored = {}
    for g, p in props.items():
        off = (p >> 8) & 0xF
        if off:
            soff = off - 16 if off >= 8 else off
            partner_i = idx.get(g, -1) + soff
            partner = order[partner_i] if 0 <= partner_i < len(order) else "?OUT_OF_RANGE?"
            mirrored[g] = partner
    if mirrored:
        pages_with_mirror_props += 1
    cmap = font.getBestCmap()
    hits = []
    for v in by_page[pn]["v"]:
        for w in v["w"]:
            for ch in w["c"]:
                g = cmap.get(ord(ch))
                if g in mirrored:
                    hits.append({
                        "loc": w["loc"], "line": w["l"], "cp": f"U+{ord(ch):04X}",
                        "glyph": g, "renders_as": mirrored[g],
                        "end": w.get("t") == "e",
                    })
    if hits:
        affected[pn] = hits
    font.close()

print(f"fonts with mirror props: {pages_with_mirror_props}/604")
print(f"pages with WRONG WORDS on iOS: {len(affected)}")
total = sum(len(v) for v in affected.values())
print(f"total wrong-rendered words: {total}")
json.dump(affected, open(f"{S}/affected.json", "w"), indent=1)
for pn in sorted(affected):
    locs = ", ".join(h["loc"] + ("(end)" if h["end"] else "") for h in affected[pn])
    print(f"page {pn}: {locs}")
