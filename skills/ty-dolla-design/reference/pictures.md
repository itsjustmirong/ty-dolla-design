# Before and after pictures

For every visible fix row (and `measure-failed` ones) a bundle shows the changed part before and after, at actual size, with a little of what is around it so the person can tell where it is. The pictures are made before anything is changed in files.

Pictures are never cropped or changed: each is a whole viewport screenshot, kept as saved. The page that shows them frames only the changed region with CSS. Each bundle round has its own folder, `audit/shots/bundle-<n>-<round>/`, and each cell its own pictures, so nothing is overwritten: a later round or cell takes new pictures under new names.

## Make them

For each cell the row applies to (one is enough when they look alike; say which. This is about pictures only: every cell is still opened and checked), numbered in the row's order (`c1`, `c2`, ...):

1. Open the cell as "Screens" in `reference/rules.md` says. Scroll so the changed elements are inside the viewport.
2. Read, with a script in the page, the union of the changed elements' `getBoundingClientRect()` (x, y, width, height in CSS pixels) and `innerWidth`.
3. Take a viewport screenshot and save it as `audit/shots/bundle-<n>-<round>/<row id>-c<k>-before.png`. This needs `environment.browser.save_picture: yes`.
4. Add the row's change to the page as a temporary style (the same one used to measure visibility), wait for layout, read the rect again (take the union of both rects), and save the second screenshot as `<row id>-c<k>-after.png`. Then remove the style and confirm the computed values are as before. Never change files for this.
5. Record the same region for both pictures:
   `bash <this skill's folder>/scripts/shot-region.sh audit/shots/bundle-<n>-<round> <row id>-c<k>-before.png <row id> '<cell>' before <x> <y> <width> <height> <innerWidth> 16`
   and the same for `after`. It keeps 16 CSS pixels of context. It refuses a picture already recorded; on any refusal, fix the cause, never reuse a name.
6. Make the page (below) and look at it yourself before sending: the change must be inside each frame.

If a screenshot cannot be saved as a file, or a script here fails: say so in the bundle for those rows, give the values before and after instead, and write `picture: not saved (<why>)` in the row's visibility field. Never send a row as visible without either pictures or that note. Such rows are not covered by "as recommended" (`reference/rules.md`, "Answers and no answer").

## Show them

1. Make one page for the round: `bash <this skill's folder>/scripts/shots-page.sh audit/shots/bundle-<n>-<round> "Bundle <n>.<round>: before and after"`. It shows each pair side by side at real size, framed on the region, with a link to each whole screenshot. A non-zero exit means no page: its rows count as not shown.
2. If a tool can publish an artifact (`environment.artifact_tool: yes`): publish that folder's `index.html` and the pictures it names as one new private artifact (visible only to the person), and put its link in the bundle. Do not share it further.
3. Otherwise: attach the folder's files to the message if this chat can show files; if not, give the path of `index.html` and of the pictures.
4. List the paths, and the link if any, at the end of the saved message in `audit/sent/`. A resend shows the same pictures: it names the earlier round's folder, word for word.
