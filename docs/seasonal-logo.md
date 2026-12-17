# Seasonal logo: the Christmas cap

From 16 December 2026 the logo wears a small red and white Santa cap, the same cap as on
sigmadev.digital and the owner's other apps. The logo itself is unchanged (not redrawn or recoloured):
the cap is a vector composited on top by `~/fleet-34725/santa/apply.mjs` on the server (sharp).
On a rounded-tile icon the tile is scaled to 74% and set lower to make room for the cap; on a
full-bleed square the cap sits on the mark. The cap stays inside the circle a maskable icon keeps.

Files changed (the build derives the favicon, the manifest icons, the apple touch icon and the
splash from the first one):

- `app/assets/icon.png`
- `app/web/favicon.png`
- `app/web/icons/Icon-192.png`
- `app/web/icons/Icon-512.png`
- `app/web/icons/Icon-maskable-192.png`
- `app/web/icons/Icon-maskable-512.png`

## Revert after the season

The originals are in git at commit `7e7ca46` (the commit before the cap). Restore them with

    git checkout 7e7ca46 -- app/assets/icon.png app/web/favicon.png app/web/icons/Icon-192.png app/web/icons/Icon-512.png app/web/icons/Icon-maskable-192.png app/web/icons/Icon-maskable-512.png 

then commit, build, diff against live and deploy as usual (or `git revert` the cap commit).
