# Brand

**buddi** is written in lowercase, with no full stop, also at the start of a sentence. Its sister app is **blankr.**, lowercase with the full stop.

## The mark

One round-ended stroke, tall on the left like the *b* of buddi, curves round to hold a single dot: a companion keeping something safe for you. It is built from the same two shapes as blankr.'s logo, a line and a full stop, drawn differently.

| | buddi | blankr. |
|---|---|---|
| Tile | Graphite | Paper white |
| Mark | A curved stroke holding a dot | An upright stroke beside a dot |

The light and dark tiles tell the two apart at a glance in the Dock, menu bar and tray.

## Colors

| Name | Hex |
|---|---|
| Graphite | `#1D1D1F` |
| Paper | `#FAFAF8` |
| Tile, top to bottom | `#343438` to `#0E0E10` |

No accent color belongs to the logo. Inside the app, controls use the system's own accent.

## Files in `assets/brand`

| File | Use |
|---|---|
| `buddi-icon.svg`, `buddi-icon-1024/512/192.png` | The app icon, for the website and listings |
| `buddi-mark.svg` | The mark alone; takes the surrounding text color |
| `buddi-mark-graphite.svg`, `buddi-mark-paper.svg` | The mark for light and for dark backgrounds |
| `buddi-wordmark-graphite.svg`, `buddi-wordmark-paper.svg` | The name, drawn with the same line |
| `favicon.ico`, `apple-touch-icon.png` | Browser and phone bookmarks |

## Using it

- Give the mark clear space of at least the width of its dot on every side.
- Show the app icon as it is. Don't recolor the tile, add effects or rotate it.
- Below 32 pixels use the supplied icon files, which use a heavier line.

## Changing it

The geometry is in `scripts/make-icons.py`. Edit it and run it; it rewrites the SVG files, the macOS icon set and the Windows icon.
