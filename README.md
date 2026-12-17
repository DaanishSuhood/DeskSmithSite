# DeskSmithSite

The website for three Windows office tools: [MergeTool](https://github.com/DaanishSuhood/MergeTool),
[SheetSplit](https://github.com/DaanishSuhood/SheetSplit) and [CSVSweep](https://github.com/DaanishSuhood/CSVSweep), at <https://desksmith.netlify.app>.
One static page. No build step, no frameworks, no analytics.

*Last updated: 17 December 2026*

## What's on it

| Section | Notes |
|---|---|
| First screen | The headline, a button to each tool, and a looping demo of all three |
| MergeTool, SheetSplit, CSVSweep | What each does, needs and can't do, with its own demo and download button |
| Download | An installer and a portable app for each, found in its latest GitHub release by the browser. Without scripts the buttons open the release page |
| Also for Windows | UltraKeys |

A new release needs no edit here. Change the text when a feature changes, and keep it in step with the app's README.

## Running and checking

| Command | Result |
|---|---|
| `python -m http.server 8766 --bind 127.0.0.1 --directory public` | The site at <http://localhost:8766> |
| `node tools/check.mjs [folder]` | Opens the site in headless Edge, checks the demos, downloads and several widths, and saves screenshots to the folder |
| `node tools/demo/make_demo.mjs [demo\|merge\|split\|sweep]` | Remakes the demos after a change to `tools/demo/scene.html` (about three minutes; needs Python with Pillow) |

## Hosting

Netlify publishes `public/` with the headers in `netlify.toml` on every push to `main`. There are no build settings.

## Licence

MIT; see [LICENSE](LICENSE). The Inter typeface is under the SIL Open Font License; see [OFL.txt](public/font/OFL.txt).
