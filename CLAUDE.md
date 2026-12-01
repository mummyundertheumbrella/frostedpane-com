# Rules for working on this site (Frosted Pane Press)

This repo deploys straight to a public website. Matthew approves every push; he should never
have to watch for old material creeping back in, or for future material going out early.
These rules exist so he doesn't have to.

## The three holding folders

- `_historical/` — retired pages, art, and copy. **Never reused on its own initiative.** Don't
  copy, move, link, load, or pull anything from here into a live page unless Matthew asks.
  When something on the live site is retired, move it here instead of deleting it, and add
  one line to `_historical/README.md` saying what it was and when it was retired.
  - **When Matthew wants to repost or rework something** that lives here, these files are the
    starting point. Build the new version in `_next-push/` as a new file (the original stays
    here as the record). To repost something exactly as it was, move it with `git mv` from
    here to `_next-push/` — never copy it, or the pre-push check will flag it as a retired
    file going live — and note the move in `_historical/README.md`.
- `_future/` — finished material held for a later trigger (layoff day, a launch date, a
  release). **Never goes out on a routine push.** Every item gets a line in
  `_future/README.md` naming what releases it. An item moves to `_next-push/` only when
  Matthew names that item and says it's time.
- `_next-push/` — work built for the upcoming push, mirroring the path it will have live
  (`_next-push/guides/new-guide.html` → `guides/new-guide.html`). Show it to Matthew; when he
  types "push", move the files into place in the same commit that goes live.

All three folders, `scripts/`, and this file are blocked from the public site. That block
must never be removed.

## Before every push

1. Run `bash scripts/check-live.sh`. If it fails, stop and fix it — do not push.
2. Show Matthew the exact changes (files added, moved, changed, removed) and wait for him to
   type "push". Nothing goes to GitHub without that.

## Other standing rules

- Never write "MUTU" in anything public; write "Mummy Under the Umbrella".
- Hidden details and easter eggs stay subtle.
- No page more than 3 clicks from the home page (2 or fewer preferred).
