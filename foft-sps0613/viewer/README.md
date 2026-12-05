# One-page F.O.F.T. viewer

Plain HTML/CSS and vanilla JavaScript. No package installation, application
backend, database, telemetry or original game input is needed. The page uses the
existing `../reports/summary.json`, the optional `source-index.json`, and one
small checked source window. It does not bundle the 2.13 MB listing.

Serve the repository with an ordinary static HTTP server and open
`foft-sps0613/viewer/`. On GitHub Pages, preserve these relative paths. The Pages
branch must copy only this viewer's HTML/CSS/JS and the following report files:

- `foft-sps0613/reports/summary.json`
- `foft-sps0613/reports/source-index.json`
- `foft-sps0613/reports/source-windows/main-21508.json`

A root landing link and `.nojekyll` are sufficient. Do not serve the entire
repository: no ROM, disk image, game INCBIN, private snapshot, checkpoint or raw
capture belongs in this site. The static reconstruction README remains on GitHub.

The three curated groups are partial, not a completeness score. Native entry
blocks are not full routine extents. Unknown/unassigned/shared states remain
distinct; music-9 is an alias of Main and adds no owner bytes.

The large Main GitHub blob cannot render source. The Galaxy-map example instead
opens a hash-checked numbered window around the independently validated label at
line 21,508 of listing commit `aab23f7b66781e4eb12661c87369e8c1839b001d`.
Its full normalized listing SHA-256 is
`eee7c745d1c3570bf99918eaf5adc611389e018e258c55a43065707b881681e2`.
The excerpt has its own digest. Checking that excerpt is not a fresh full-file
browser hash or a runtime witness. The immutable full Raw link remains available.
Other entries explicitly lack exact post-package line maps; row IDs and the next
label are never substituted for them. No listing is split or reconstructed here.
