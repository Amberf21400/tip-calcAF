# Tool Tip Calculator

Takes a V-tool angle, a cut depth and the top width of the cut, and returns the flat tip width the tool needs.

    tip = top width - 2 x cut depth x tan(half angle)

## Where things are

| Path | What it is |
|---|---|
| `index.html` | The calculator. This is the live page (GitHub Pages) and the source for everything else. |
| `manifest.webmanifest`, `sw.js`, `icon-*.png` | Make it installable on Android and usable offline. |
| `offline/` | The package for PCs without internet, copied to a shared network folder. See `offline/README.txt`. |
| `offline/TipCalc-Share.zip` | The whole `offline/` package in one download. Generated, do not edit. |
| `build-offline.py` | Regenerates `offline/modern.html` and `offline/TipCalc-Share.zip`. |
| `check-parity.py` | Runs the same inputs through `index.html` and `offline/classic.hta` and compares the answers. |

## Changing things

- Desktop size: the `--desktop-scale` number at the top of the CSS in `index.html` (1 = full size). To try another size without editing, add `?scale=0.9` to the address.
- Per-PC settings for the offline package go in that PC's `local.ini`, which overrides the shared `settings.ini`.
- After any change to `index.html` or `offline/`, run `python3 build-offline.py`, then `python3 check-parity.py`, and commit everything.
- `offline/classic.hta` is the separate plain version for Windows XP and has its own copy of the calculator logic. Change the math in both places.
