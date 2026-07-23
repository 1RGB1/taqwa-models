# QCF v1 iOS word-swap fix (2026-07-23)

**Bug**: FontForge-era AAT tables (`prop` with bogus mirror-pair offsets, plus
`morx`/`feat`) in the QCF page fonts make iOS CoreText render some words as a
DIFFERENT word (mirror substitution in RTL). FreeType/Android/HarfBuzz ignore
AAT tables, so only iOS shows it.

**Affected pages** (word locations in affected.json / swap_report.txt):
105 (An-Nisa 4:171,173), 237 (Yusuf 12:15-20), 270 (An-Nahl 16:27-31),
552 (As-Saff 61:6-11), 554 (Al-Jumu'ah 62:9-11 + Al-Munafiqun 63:2).
40 words total rendered wrong on iOS.

**Fix**: strip `morx`, `prop`, `feat` from all 604 TTFs (fontTools). Glyph
outlines + cmaps byte-identical; verified 746 CoreText glyph placements on the
5 affected pages = 0 mismatches. The 604 modified TTFs are in ../mushaf/
(uncommitted — review then commit+push).

**After pushing**: in the app repo update services/qcfFontLoader.ts:
- PIN -> new taqwa-models commit hash
- FONT_VERSION -> "3-noaat" (full re-download), OR add a targeted one-time
  delete of pages [105,237,270,552,554] to avoid re-downloading all ~90MB.

Scan tooling: scan_all.py (find affected words), ct_render.swift (CoreText proof).
