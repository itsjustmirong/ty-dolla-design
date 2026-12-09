# Before and after pictures

For every visible fix row (and `measure-failed` ones) a bundle shows the changed part before and after, at actual size, with a little of what is around it so the person can tell where it is. The pictures are made before anything is changed in files.

## Make them

For each cell the row applies to (one is enough when they look alike; say which):

1. Open the cell as "Screens" in `reference/rules.md` says. Scroll so the changed elements are inside the viewport.
2. Read, with a script in the page, the union of the changed elements' `getBoundingClientRect()` (x, y, width, height in CSS pixels) and `devicePixelRatio`.
3. Take a viewport screenshot and save it as a file under `audit/shots/raw/`. This needs `environment.browser.save_picture: yes`.
4. Add the row's change to the page as a temporary style (the same one used to measure visibility), wait for layout, read the rect again (take the union of both rects), and take the second screenshot. Then remove the style and confirm the computed values are as before. Never change files for this.
5. Crop both to the same region:
   `bash <this skill's folder>/scripts/shot-crop.sh <raw.png> audit/shots/<row id>-before.png <x> <y> <width> <height> <dpr> 16`
   and the same for `-after.png`. The crop keeps 16 CSS pixels of context and records the real (CSS) size in `audit/shots/shots.tsv`.
6. Look at both crops yourself before sending: the change must be inside them.

If a screenshot cannot be saved as a file, or `sips` is missing: say so in the bundle for those rows, give the values before and after instead, and write `picture: not saved (<why>)` in the row's visibility field. Never send a row as visible without either pictures or that note.

## Show them

1. Make one page for the bundle: `bash <this skill's folder>/scripts/shots-page.sh audit/shots "Bundle <n>.<round>: before and after" <row id>...`. It shows each pair side by side at real size.
2. If a tool can publish an artifact (`environment.artifact_tool: yes`): publish `audit/shots/index.html` and the pictures it names as one new private artifact (visible only to the person), and put its link in the bundle. Do not share it further.
3. Otherwise: attach the picture files to the message if this chat can show files; if not, give their paths (`audit/shots/<row id>-before.png`, `-after.png`, and `audit/shots/index.html`).
4. List the paths, and the link if any, at the end of the saved message in `audit/sent/`.
