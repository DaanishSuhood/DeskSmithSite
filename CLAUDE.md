# DeskSmithSite

Static website for MergeTool, SheetSplit and CSVSweep, served from `public/`. Plain HTML, CSS and JavaScript. Built from
UltraKeysSite's structure, and follows the same rules.

## Decided by the user

- The site is called DeskSmith; the apps keep their own names. The headline is "Merge the letters. Split the workbook. Search the CSVs."
- The first screen has one demo that goes through all three tools, and a button to each tool's section.
- White background for every visitor: no dark theme and no coloured bands. Blue marks what to click.
- The sample person is called John, and all sample data is made up.

## Rules for the text

- Every claim must match the app: check its README and code first. Say what each tool needs and can't do.
- It names no competing tool and doesn't say "free" or "open source".
- Keep the warning that Start Merge sends emails at once. The app has no draft step and doesn't ask first.
- Never write a version number in the page. `download.js` finds each release from `data-repo` and `data-get`.
- The security policy in `netlify.toml` allows no inline scripts or `style` attributes, and connects only to `api.github.com`.

## Pictures of the apps

`tools/demo/img/` holds pictures of the real apps. To retake them, run `tools/screenshots/run.sh <new empty folder>` in Git Bash,
with the three apps cloned beside this repo.

**MergeTool can send real email, and it contacts Outlook as soon as it starts.** So the pictures never come from the real script:
`patch.py` makes scratch copies in which every COM call goes to `NoOffice`, a class that does nothing, and stops if any is
left. The copies' windows are invisible and never take the focus, and errors go to a log instead of a dialog. Keep it that way.
The merge, split and search loops are the apps' own; CSVSweep really searches the files from `make_csv.py`.

## Demos

`make_demo.mjs` draws `scene.html` one state at a time. The app windows are the pictures above; the letters, sheets and file lists
beside them are drawn, so don't call it a recording. If the drawn part shows something an app made, use the name the app gives it.
Each scene is made wide, narrow (phones) and as a still for reduced motion. `.demo` on the page always has a Pause button.

## Link preview

`public/og.png` (1200 × 630) is `tools/og.html` drawn by headless Edge. To remake it, run in PowerShell from the repo:
`& "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" --headless=new --user-data-dir="$env:TEMP\og" --allow-file-access-from-files --hide-scrollbars --window-size=1200,630 --force-device-scale-factor=1 --screenshot="$PWD\public\og.png" "file:///$PWD/tools/og.html"`.

## Hosting

Live at https://desksmith.netlify.app; Netlify deploys every push to `main`. It adds a comment and its badge script to the page by
itself, so the live HTML differs from the repo by those lines. UltraKeysSite links to `#mergetool`, `#sheetsplit` and `#csvsweep`,
so keep those ids.

## Checking

Run `node tools/check.mjs <folder>` after a change, and look at the screenshots.
