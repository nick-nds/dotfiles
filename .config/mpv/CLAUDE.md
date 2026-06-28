# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

mpv player configuration, symlinked from `~/.config/mpv` → `~/dotfiles/.config/mpv`.
It is deliberately set up as a **dual-purpose video player and music player** — most
of the non-default config exists to make audio-only playback (album art, gapless,
visualizers, playlist looping) behave like a dedicated music app.

There is no build/test step. "Running" a change means launching mpv and observing it:

```bash
mpv <file-or-url>              # config is picked up automatically
mpv --idle --force-window=yes  # exercise the [Idle] / music-player window path
mpv -v ...                     # verbose: surfaces Lua script load errors
```

## Layout

- `mpv.conf` — global options + profiles. Profiles auto-apply by condition:
  `[Idle]` (idle screen), `[extension.mkv|mp4|webm]`, `[protocol.http|https]`
  (streaming cache tuning), and `[music]` (applied manually / for audio sessions).
- `input.conf` — key bindings. **This file wins over script default bindings** when
  the same key is registered in both places.
- `script-opts/osc.conf` — options for the `modern.lua` OSC (the `osc.conf.bkp` is a
  kept reference, not loaded).
- `scripts/` — user Lua scripts, all auto-loaded by mpv on startup.
- `fonts/` — bundled OSD icon font.
- `watch_later/` — **runtime state**, not config. `save-position-on-quit=yes` writes
  resume points here. Don't hand-edit; these get committed to the repo as noise.

## Scripts and their bindings

Scripts register their own bindings via `mp.add_key_binding`; `input.conf` re-binds
the same keys to `script-binding <name>` to make the mapping explicit and authoritative.
When changing a binding, **update both** `input.conf` and the script, or they drift.

- `modern.lua` — third-party OSC (maoiscat mpv-osc-morden, 2k+ lines). `osc=no` in
  `mpv.conf` disables the built-in OSC so this one takes over. Configured by `script-opts/osc.conf`. Treat as vendored; prefer config over editing.
- `visualizer.lua` — audio visualizers via ffmpeg `lavfi` filters (showcqt, showspectrum,
  showwaves, avectorscope, showfreqs). Bindings: `v` toggle, `V` cycle, `ctrl+v` info.
- `music-info.lua` — formatted metadata OSD. Bindings: `t` full, `T` minimal, `shift+p` playlist.
- `url-input.lua` — play remote URLs. Script messages `play-url` / `add-url`; key `ctrl+o`.
- `sponsorblock.lua` + `sponsorblock_shared/` — SponsorBlock segment skipping for YouTube;
  the `.py` does the API/database work, `main.lua` is an mpv-0.33 compat shim (keep it).
  Bindings `g`/`G` set/submit, `h`/`H` vote.
- `notify-send.lua` — desktop notification on `file-loaded`, finds `cover.*`/`folder.*` art.

### Known binding collisions (intentional but easy to trip over)
`input.conf` binds `v`, `h`, `j`, `k`, `t`, `T` to seeking/subtitle actions, while
scripts also claim some of these (`v`→visualizer, `h`/`H`→sponsorblock vote, `t`/`T`→music-info).
Because `input.conf` is authoritative, the script's default key is effectively shadowed
unless `input.conf` points it at the `script-binding`. Check `input.conf` first when a
key "doesn't do what the script says."

## Conventions / gotchas

- `ytdl_hook-ytdl_path=/sbin/yt-dlp` — hard-coded yt-dlp path; verify it exists on the
  host before assuming URL playback works.
- Screenshots go to `~/Pictures/mpv/` (must exist).
- `loop-file=inf` and `loop-playlist=inf` are on by default — expect things to loop.
- Lua scripts have no automated tests; validate by launching mpv with `-v` and watching
  for `[script]` load errors in the terminal.
