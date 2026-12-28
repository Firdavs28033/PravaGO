# Road signs

The signs of Annex 1 of the traffic rules (YHQ, Cabinet of Ministers resolution 172/2022, edition of 2026-10-30, `docs/LEGAL_REFERENCES.md`) for the "Yoʻl belgilari" section.

## State (2026-12-28)

| | Signs |
|---|---|
| In the annex, with a name and text in three languages (`content/signs/texts.json`) | 297 |
| Drawn, ready to import (`content/signs/signs.json`, `assets/`) | 254 |
| Left out: no reliable source for the official picture | 43 |
| Checked by a qualified instructor | **0** |

**No sign is reviewed yet**, so staging, beta and production packs leave them all out; only dev packs contain them, marked as unreviewed content. The committed `[SYNTHETIC]` starter pack is unchanged.

Missing pictures: 1.25.2, 1.25.3, 1.33, 1.35, 3.35, 5.15.2–5.15.4, 5.20.4, 5.20.5, 5.42–5.48, 5.47.1, 5.47.2, 6.3.2, 6.17, 6.21, 6.24, 6.26–6.28, 7.2.5, 7.2.6, 7.6.2–7.6.9, 7.20, 7.22.1, 7.22.2, 7.23–7.26. We know their names, not what they look like (or which picture has which number), and a guessed sign would teach the wrong thing. Needed: the pictures of Annex 1 from lex.uz or an instructor's sign book. Then add a drawing in `draw_signs.py` and take the code out of `UNKNOWN`.

## Sources

- **Uzbek text**: 198 descriptions are the annex text, shortened (`"text": "rules"`). General paragraphs that apply to many signs, such as exemptions for drivers with disabilities, were dropped for length: a reviewer should decide whether any must come back. For the other 99 the annex gives only a name, so the sentence is ours (`"text": "own"`).
- **Uzbek Cyrillic**: transliterated from Latin. **Russian**: our own translation, not the official Russian text.
- **Drawings**: made by `draw_signs.py`, following the official descriptions and the GOST R 52290 family the Uzbek signs belong to. They are not traced from pictures of the annex; proportions are close, not exact. Place names, numbers and distances on them are examples.
- **Pictograms**: Material Design Icons 7.4.47 (Apache-2.0; its text is in the app's licence list), Temaki 5.13.0 and Maki 8.2.0 (CC0), and two of our own. `icons.json` names the set of each one.

## Change, import, review

```bash
pip install fonttools                      # only the drawing script needs it
python content/signs/draw_signs.py         # rewrites assets/*.svg and signs.json

cd backend
python manage.py import_content ../content/signs/signs.json --media-root ../content
# copy content/signs/assets/ to <media-root>/signs/assets/ of the machine that builds packs
python manage.py build_content_pack ...    # docs/CONTENT_PACKS.md
```

Review happens in the admin, on each sign: compare the picture and the three texts with the annex, then tick **reviewed**. Importing a sign again keeps the tick, unless its picture or a text changed.

`Sign.reviewed` decides where a sign may go: dev packs take every sign and set `contains_unreviewed`; other channels take reviewed (or, in staging, synthetic) signs only.

## In the app

The section searches by number ("3.2" also finds 3.20) or by words of the name, in Latin or Cyrillic letters. The pack format did not change, so installed apps can read a pack with signs; without the new version the group 7 heading reads "other signs".
