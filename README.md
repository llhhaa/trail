# trail

A small CLI that records where your workstreams stand and renders them as an HTML board you can view three ways.

Each workstream is a **track**: a row of **phases**, with the phase in progress lit up. Tracks can be active, parked or done, and phases can carry GitHub PR links and a one-line note.

It's built to be driven by coding agents (Claude Code, opencode, …) as they plan and ship work, with a human glancing at the board. Plan documents stay the human-readable record; the board only tracks position.

## Requirements

- Ruby 3.4 or newer (tested on 3.4 and 4.0). Stdlib and Minitest only, no other gems.
- `trail open` uses macOS `open`. Elsewhere, open `trail.html` yourself.

## Install

```sh
git clone https://github.com/llhhaa/trail.git ~/repos/trail
ln -s ~/repos/trail/bin/trail ~/bin/trail
```

`bin/trail` resolves its own symlink, so it runs from any directory.

## Usage

```sh
trail track add billing-api --name "Billing API" --repo widgets --plan ~/plans/billing-api-plan.md
trail phase add billing-api 1 --title "Base endpoints"
trail phase add billing-api 2 --title "Webhooks"
trail phase set billing-api 1 --status active
trail pr add billing-api 1 https://github.com/acme/widgets/pull/123
trail advance billing-api          # active phase(s) → done, first todo → active
trail note billing-api "PR 123 in review; next: webhook retries"
trail show                         # text summary, for agents and humans
trail open                         # render and open the board
```

Run `trail help` for every command.

- Phase statuses: `todo`, `active`, `blocked`, `done`, `skipped`.
- Track statuses: `active`, `parked`, `done`. Routes: `main` (default) or `side`. Boards that still store the old `cutoff` route load as `side`.
- Errors go to stderr as `trail: …` with exit status 1. Agents should report them rather than work around them.

## Views

The board has three views. Switch between them with the buttons in its header.

- **Night** (the default): flat and dark. Phases are framed cards joined by a cobblestone path that wraps from row to row, and the phase in progress is lit by a pixel streetlight under a skyline of lit windows. When nothing is in progress, an unlit lantern on the path marks where to resume. Status words (NOW, BLOCKED, Done, Skipped) carry state, so nothing relies on colour alone.
- **Paper**: the same layout in ink on paper.
- **Pioneer**: a pixel-art frontier, where phases are landmarks on a dirt trail that wraps from row to row, and a covered wagon marks the phase in progress or waits on the trail where work resumes. Its copy follows suit: parked tracks are "camped" and done ones "arrived".

The choice is saved in `localStorage` under `trail:theme`, falling back to `sessionStorage` where that's unavailable (e.g. Safari on `file://`), so the 30-second refresh keeps it. Add `?theme=night`, `?theme=paper` or `?theme=pioneer` to the URL to override it. Without JavaScript the board shows Night. Fonts load from Google Fonts and fall back to system fonts offline.

## Storage

| Variable | Default | Purpose |
|---|---|---|
| `TRAIL_HOME` | `~/handoff` | Holds `trail.json`, `trail.json.bak`, `trail.html` and `.trail.lock` |
| `TRAIL_DEPLOY` | unset | If set, every write also publishes `trail.html` to this path, e.g. a web server's root |

Every write takes an `flock`, writes through a temp file and rename, keeps the previous `trail.json` as `trail.json.bak`, and re-renders the HTML inside the lock. That makes it safe for several agent sessions to share one board. The page refreshes itself every 30 seconds.

Change `trail.json` only through the CLI. With Claude Code, you can enforce that in `settings.json`:

```json
{
  "permissions": {
    "allow": ["Bash(~/bin/trail:*)"],
    "deny": ["Edit(~/handoff/trail.json)", "Edit(~/handoff/trail.html)"]
  }
}
```

An `Edit(...)` deny rule also blocks Write, so a separate `Write(...)` rule isn't needed.

## Agent skill

[`examples/skills/trail/SKILL.md`](examples/skills/trail/SKILL.md) is a sample [Agent Skill](https://docs.claude.com/en/docs/claude-code/skills) that teaches an agent the commands and when to use them. Copy it into `~/.claude/skills/trail/` (or your harness's skills directory) and adapt it, or layer your own conventions on top in a second skill.

## Development

```sh
bin/test
```

The tests use Minitest and run against a temporary `TRAIL_HOME`.

## Art

All sprites are original pixel maps in `lib/trail/sprites.rb` and `lib/trail/scenery.rb`, rendered to inline SVG. The Night and Paper skyline is generated from `lib/trail/facade.rb`, and the empty-board sprig is drawn in `lib/trail/assets/sprig.svg`.
