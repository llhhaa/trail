---
name: trail
description: Record workstream progress on the trail board with ~/bin/trail. Use when a plan is written, a phase starts or finishes, a PR is opened for tracked work, work is blocked or parked, a handoff is written for a tracked plan, or the user asks to update or check the trail.
---

The trail board (`trail.json` in `$TRAIL_HOME`, default `~/handoff`, rendered next to it as `trail.html`) records where each workstream stands. Plan documents stay the human-readable record; the board only records position. Change it with `~/bin/trail`.

If `TRAIL_DEPLOY` is set, every write also copies the rendered `trail.html` to that path, and `~/bin/trail render` republishes on demand. Each machine keeps its own board; don't assume another machine's writes show up.

Rules:

- Always call `~/bin/trail` by absolute path. `~/bin` may not be on the agent PATH.
- Never edit `trail.json` or `trail.html` by hand. If the script refuses (`trail: …` on stderr, exit 1), report the error to the user and don't work around it.
- Run `~/bin/trail show` first to get track ids and phase keys.
- Ask the user before adding, removing, or seeding tracks they didn't ask about. Updating phases of work you're doing doesn't need asking.
- Track id is a lowercase slug, usually taken from the plan's filename (`billing-api-plan.md` → `billing-api`). `--name` is a short display name ("Billing API").
- `--repo` is the main repo's directory name, never a worktree's. Run `git rev-parse --path-format=absolute --git-common-dir` on its own and take the name of the directory containing the returned `.git`.

```
~/bin/trail track add ID --name NAME [--route main|cutoff] [--repo R]... [--plan PATH]...
~/bin/trail track set ID [--name NAME] [--status active|parked|done] [--route main|cutoff] [--repo R]... [--plan PATH]...
~/bin/trail track rm ID
~/bin/trail phase add TRACK KEY --title TITLE [--after KEY] [--status STATUS]
~/bin/trail phase set TRACK KEY [--title TITLE] [--status STATUS]
~/bin/trail phase rm TRACK KEY
~/bin/trail advance TRACK
~/bin/trail pr add TRACK KEY URL
~/bin/trail pr rm TRACK KEY URL
~/bin/trail note TRACK "TEXT"
~/bin/trail show [TRACK]
~/bin/trail open
```

- Phase statuses: `todo`, `active`, `blocked`, `done`, `skipped`. Track statuses: `active`, `parked`, `done`.
- Track routes split "On the trail" into "Main roads" (`main`, the default) and "Passes & cutoffs" (`cutoff`). When adding a track, ask the user which route it takes unless they said.
- Phase keys come from the plan as written (`1`, `8a`, `A2`, `0`). A plan without phases gets one phase keyed `1`.
- `track set --repo/--plan` append; they don't replace. Plan paths must exist.
- `advance` marks every active phase done and makes the first `todo` phase active.
- `pr add` takes the full GitHub PR URL (from `gh pr create` or `gh pr view --json url`). A PR can sit on several phases; re-adding one is a no-op.
- A note is one line, at most 160 characters, and replaces the previous note. Say what's next and what it's waiting on; the phases already show what's done.
- Stdout is one result line, or the `show` output. Relay it in a few words.

| Moment | Command |
|---|---|
| Plan written | `track add ID --name … --repo … --plan …`, then `phase add` for each phase in plan order |
| Phase starting | `phase set TRACK KEY --status active` |
| Phase finished | `advance TRACK` if the next phase starts now, otherwise `phase set TRACK KEY --status done` |
| PR opened | `pr add TRACK KEY URL` for each phase the PR covers |
| Blocked or paused | `phase set TRACK KEY --status blocked`, or `track set ID --status parked` for the whole track |
| Phase dropped or superseded | `phase set TRACK KEY --status skipped` |
| Phase inserted into the plan | `phase add TRACK KEY --title … --after KEY` |
| Work continues in another doc | `track set ID --plan PATH` |
| Handoff written | `note TRACK "…"` |
| Track finished | `track set ID --status done` |
