# fleet-lens

A float that browses every Fleet v3 resource kind, Tasks first, read through
the JSON the `fleet` CLI prints.

## What you see

A float over the interface, not a slot: a rail of every Fleet kind with its
count, a table of the selected kind's resources, and a resource read as YAML
on `enter`. `Alt+K` or the palette's `Fleet: open Lens` opens and closes it.
Rows that need a person (`!`, `?`) come first.

## Interface

- Reads: the settings below, `thurbox.runs` (its own answers, keyed `fl:*`)
  and `thurbox.theme.roles` (its colours). Settings, under `fleetlens`:
  - `fleetlens.machine`, string, default `local`. Where `fleet` runs. Only
    `local` works.
  - `fleetlens.bin`, string, default `fleet`. A name on PATH or an absolute
    path.
  - `fleetlens.config`, string, default empty. Passed to `fleet` as
    `--config`; empty lets fleet pick its own config.
- Runs: `fleet version --json`, `fleet list plugins --json`,
  `fleet list <kind> --json` and `fleet get <kind> <name>`, each through `sh`
  as `date +%s; …`, with `awk` trimming each list. Only while the float is
  open: lists and the open resource every 3 seconds, counts every 10, the
  version and plugins every 300. It declares the `run` capability for that.
- Exposes: no setting for other mods, no `store` key and no `user.*` event.
  It writes nothing to Fleet. Actions anything can invoke:
  `fleetlens.toggle`, `fleetlens.select_kind {kind}`, `fleetlens.select {name}`,
  `fleetlens.view {name?}`, `fleetlens.follow {kind, name}`; all but the
  first act only while the float is open.
- Keys: `alt+k` opens or closes the float (global). While it is open it takes
  every key: `j`/`k` move, `tab`/`shift+tab` or `h`/`l` change kind, `1`…`9`
  pick a kind, `enter` reads a resource, `R` asks fleet again, `esc`/`q` leave
  a resource, then close.

## Setup

1. Run `thurbox-cli mod check`.
2. Make sure `fleet` v3, `sh`, `awk` and `date` are on this machine's PATH.
   If `fleet` is elsewhere, set `fleetlens.bin` to its absolute path. If the
   user keeps Fleet's config in a non-default file, set `fleetlens.config`.
3. On thurbox before 3.33.0 only: the pane needs the user's trust to run
   `fleet`. Ask the user to open Settings (`Ctrl+,`), press `]`, select
   `thurbox-fleetlens/plugins/88_fleet_lens.lua`, press `t`, then `t` again to
   confirm. From 3.33.0 it holds `run` as soon as it loads; skip this step.

## Integration

This mod provides no topic and accepts none.

## Watch out

- Install it from git (`git+https://github.com/Thurbeen/thurbox-fleetlens`),
  never as a single file: the pane requires its modules by the clone's
  directory name, `thurbox-fleetlens`.
- It runs `fleet` on this machine every few seconds while open. It never runs
  on another machine: thurbox refuses a mod's program there, so leave
  `fleetlens.machine` at `local`.
- Before thurbox 3.33.0, `Alt+K` without trust opens a float that only says
  how to give it, and every `mod update` that changes the pane file needs
  trust again.
- If fleet fails, the float keeps the last rows greyed out under a banner with
  the reason. "No Tasks" means fleet really answered with an empty list.
- One list must fit in 256 KiB; past that the float says so instead of
  drawing.
- Another mod may claim `Alt+K`. `mod check` names a clash.

## Remove

none

## Done when

`thurbox-cli mod check` exits 0, and `Alt+K` shows the Kinds rail with counts
and the Task table filled from `fleet`, or "No Tasks" when
fleet has none.
