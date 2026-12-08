# Fleet Lens

A [thurbox](https://github.com/Thurbeen/thurbox) float that browses every
resource kind [Fleet](https://github.com/Thurbeen/thurbox/tree/main/docs/fleet)
v3 serves, Tasks first. It reads Fleet only through the JSON the `fleet` CLI
prints, and writes nothing to Fleet.

![Fleet Lens in thurbox's Doom theme: Alt+K opens it on four Tasks with every kind counted on the rail; j moves to a shipped Task, enter reads it as YAML, tab steps through the kinds to its ChangeRequest, esc closes it](https://github.com/Thurbeen/thurbox-fleetlens/releases/download/v0.1.0/demo.gif)

`demo/record.sh` records the demo in a throwaway HOME against a scratch Fleet
store on the fake runtime, so no agent runs. The GIF is a release asset, never
committed.

## Install

```sh
thurbox-cli mod install git+https://github.com/Thurbeen/thurbox-fleetlens
thurbox-cli mod check
```

`RECIPE.md` tells the agent that installs the mod what it needs and offers.

On thurbox before 3.33.0, trust the pane, because it runs `fleet`: Settings
(`Ctrl+,`) → `]` → select `thurbox-fleetlens/plugins/88_fleet_lens.lua` → `t`,
then `t` again to confirm. Until then, Alt+K opens the pane and says so.
From 3.33.0, a mod holds `run` as soon as it loads.

`thurbox-cli mod update` fetches a newer version. Before 3.33.0, a changed
pane file needs trust again.

## Keys and palette actions

| Key | Does |
| --- | --- |
| `Alt+K` | Open or close the Lens |
| `j` / `k`, `↓` / `↑` | Move the selection, or scroll a resource |
| `PgDn` / `PgUp` | Move or scroll a screenful |
| `g` / `G`, `Home` / `End` | Go to the first / last row or line |
| `tab` / `shift+tab` | Next / previous kind |
| `l` / `h`, `→` / `←`, `Ctrl+L` / `Ctrl+H` | Next / previous kind, from the table |
| `1` … `9` | The kind at that place on the rail, from the table |
| `enter` | Read the selected resource as YAML |
| `R` | Ask fleet again now |
| `esc`, `q` | Leave a resource; close the Lens |

Palette: `Fleet: open Lens` opens or closes it.

Mouse: click a kind or a row to select it, double-click a row to read it,
turn the wheel to move or scroll, click a link under the table to go to the
resource it names, click a footer hint to press its key, and click outside
the Lens to close it.

To copy text, hold `Shift` and drag to use your terminal's own selection.

## What it shows

The rail lists every kind, with a count that refreshes every 10 seconds and
on `R`. `…` is a count not in yet; `?` is one fleet could not tell.

Task rows that need a person come first, and the header counts them:

| Marker | Means |
| --- | --- |
| `!` | The `NeedsAttention` condition is True |
| `?` | The worker asked a Question nobody has answered |

Then open work, then settled work (`Concluded`, `Settled`), newest first.

| Task column | From |
| --- | --- |
| PHASE | `status.phase` |
| AGENT | `status.agentState` |
| SESSION | `status.sessionState`, after the host when it is not `local` |
| GEN | Brief generation / spec generation; red when they differ |
| RESULT | `status.result.outcome` |
| CR | Number of declared ChangeRequests |
| AGE | Time since creation |

Every other kind shows NAME, PHASE, COND (one glyph per condition: `●` True,
`○` False, `?` Unknown), SYNC (`✓` when the status observed the current
generation, `±` when not) and AGE. A ChangeRequest also shows CHANGE: its pull
request as `owner/repo#N`, or its merge request as `group/project!N`.

The line under the table shows why a `!` or `?` row needs a person, and links
the resources the selected row names: a Task's TaskConfig and declared
resources, a TaskConfig's EnvProviders.

Colours come from thurbox theme roles, so they follow your theme.

If fleet fails, the Lens keeps the last rows on screen, greyed out, under a
banner with the reason. "No Tasks" means fleet answered with an empty list.

## Settings

In Settings, under `fleetlens`:

| Setting | Default | Meaning |
| --- | --- | --- |
| `machine` | `local` | Where `fleet` runs. Only `local` works: thurbox runs a mod's program on this machine only |
| `bin` | `fleet` | The fleet binary: a name on PATH or an absolute path |
| `config` | empty | Passed to fleet as `--config`. Empty lets fleet use `FLEET_CONFIG`, then the per-user config |

## Remove

```sh
thurbox-cli mod remove git+https://github.com/Thurbeen/thurbox-fleetlens
```

## Requirements

- thurbox 3.24.0 or later.
- The `run` capability, to run `fleet`.
- `fleet` v3, `sh`, `awk` and `date` on this machine: the command prints
  `date +%s` first because the mod VM has no clock, and `awk` trims each list.
  POSIX only.

## Interface

The Lens knows no other mod. This is everything it reads and offers, for
anyone wiring it to something else.

Reads:

| Input | Shape |
| --- | --- |
| Setting `fleetlens.machine` | string, default `local` |
| Setting `fleetlens.bin` | string, default `fleet` |
| Setting `fleetlens.config` | string, default empty |
| `fleet version --json` | the built-in kinds and Fleet's version |
| `fleet list plugins --json` | each registered Fleet plugin's kinds |
| `fleet list <kind> --json` | one kind's resources, and the rail's counts |
| `fleet get <kind, lower case> <name>` | the resource being read |
| `thurbox.runs` | the answers to the runs above, keyed `fl:version`, `fl:plugins`, `fl:counts:<kinds>`, `fl:list:<kind>`, `fl:get:<kind>/<name>` |
| `thurbox.theme.roles` | the theme's colours, through thurbox's `lib.theme` |

Each fleet call runs through `sh` with the `run` capability, as
`date +%s; …`, with `--config <config>` when that setting is set.

Offers:

| Output | Shape |
| --- | --- |
| Actions | `fleetlens.toggle`, `fleetlens.select_kind {kind}`, `fleetlens.select {name}`, `fleetlens.view {name?}`, `fleetlens.follow {kind, name}`; all but the first act only while the Lens is open |
| Pane | `fleetlens`, a float, order 88, not focusable |
| Key | `Alt+K`, global, runs `fleetlens.toggle` |
| Palette | `Fleet: open Lens`, runs `fleetlens.toggle` |

Its own `state` holds `open` and `kind`. It writes no `store` key, writes
nothing to Fleet, and exposes no file or CLI.

## Limits

- Read-only: no actions, filter or attach.
- Links go one way: a ChangeRequest does not link back to its Task.
- One list must fit in 256 KiB, thurbox's cap on one run. `awk` trims it to
  the fields the table reads and cuts strings over 240 characters. Past the
  cap, the Lens says so instead of parsing a cut answer.

## Develop

```sh
selene . && stylua --check .     # lint, against the sandbox in thurbox.yml
tests/run.sh                     # unit tests, Lua 5.4
tests/e2e/lens_lists_tasks.sh    # real thurbox and fleet in tmux, throwaway HOME
demo/record.sh [out.gif]         # re-record the demo, outside the repository
```

The e2e needs `tmux`, `python3`, `thurbox`, `thurbox-cli` and `fleet`, at the
versions `.github/workflows/ci.yml` pins. `demo/record.sh` also needs
`asciinema` and `agg`. It records in thurbox's Doom theme and writes the GIF
to `$TMPDIR/fleet-lens/demo.gif` unless given a path. Upload it as a release
asset with `gh release upload <tag> "$TMPDIR/fleet-lens/demo.gif" --clobber`
and point the README at its download URL.

## License

MIT
