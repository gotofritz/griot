# Plan 001: griot v1

Status: active. Nothing in this plan is built yet; the first work is
[#2](https://github.com/gotofritz/griot/issues/2).

## Purpose

I keep several terminal tabs per project in cmux (one workspace is one
project) and forget why I did things. griot passively records what I type,
asks an LLM what I was trying to do, and keeps those summaries per phase of a
project. On request it turns a phase into a blog-post seed.

The motivating example is a burst like this, which is one piece of work (find
where OpenCode keeps its config), not six commands:

```
la /etc/opencode/
la "/Library/Managed Preferences/"
la ~/.config/opencode/service.json
cat ~/.config/opencode/service.json
ls -la ~/.config/opencode/
```

Wanted, and nothing else for v1:

- record commands per project, without ever getting in the way of the shell
- summarise bursts of commands into intent, on a schedule or by hand
- ignore some projects, clear old data, break off a phase, list summaries
- turn a phase's summaries into a blog-post seed, by hand

## What cmux gives us

From cmux's CLI reference page, and for events from `docs/events.md` in
[manaflow-ai/cmux](https://github.com/manaflow-ai/cmux) (read at commit
`1d4e812`, 2026-12-02). A cmux maintainer confirms in a comment on
[manaflow-ai/cmux#3325](https://github.com/manaflow-ai/cmux/issues/3325) (Sep
2026) that the stream shipped in v0.64.25. `cmux events` runs on cmux 0.65.2
(113) and emits the frames the doc describes (`ack`, `heartbeat` and `event`,
with `seq` and `boot_id`). The CLI reference page does not mention events at
all, so it lags the source. **Confirmed by hand on 0.65.2 (2026-12-02):** the
stream reports what is done to the app (selecting a workspace, splitting a pane)
but nothing typed into a terminal. The rest of the spike is in
[#2](https://github.com/gotofritz/griot/issues/2).

**A control API.** A Unix socket (`/tmp/cmux.sock`, or `$CMUX_SOCKET_PATH`)
taking one newline-terminated JSON request per call, mirrored by the `cmux` CLI:
workspaces, surfaces, `system.identify`, notifications, sidebar status and
`sidebar_state` (cwd, git branch, ports).

**An event stream.** `cmux events` on the CLI, or the socket method
`events.stream`: newline-delimited JSON, each event with a `seq` and a `boot_id`,
resumable with `after_seq`, with a bounded in-memory replay (4,096 events). The
same events are appended to `~/.cmuxterm/events.jsonl` (16 MiB, rotated,
best-effort: it drops lines under disk backpressure).

- It reports: window, workspace, pane and surface lifecycle and focus
  (`workspace.selected`, `surface.focused`, `workspace.renamed`, ...),
  notifications, sidebar metadata, `program_status.changed` (OSC 7501: state,
  kind, progress) and agent-hook events (`agent.hook.<Name>`, with session id,
  hook name, tool name and phase).
- It does **not** report typed shell commands. Text is redacted by design:
  notification text and sent input come as lengths, and
  `workspace.prompt.submitted` has `message` null, a short preview and a length.
  Nothing in the event catalogue gives the command line a shell ran.
- Its events are local-sensitive data, not to be forwarded without opt-in.
- Events can also be POSTed to a URL by a `webhook` action in
  `~/.cmuxterm/automations.json`. Retries are not implemented, and an
  `Authorization` header needs an https URL, so a subscriber on `cmux events`
  is the better fit.
- #3325 proposes `surface.cwd_changed` and `surface.foreground_process_changed`.
  Neither is in the upstream event catalogue, so assume they do not exist; a
  `cmux capabilities` run on the installed version can say for certain.

**Environment.** Every cmux-managed terminal has `CMUX_WORKSPACE_ID` and
`CMUX_SURFACE_ID` set. The socket's default access mode is **cmux processes
only**: only processes started inside a cmux terminal may connect, so a launchd
job could not. `~/.cmuxterm/events.jsonl` is an ordinary file and needs no
socket.

So the source of **command text is still the shell**. The event stream is a
second source, for structure: which tab I was in and for how long, workspace
names and renames, and what an agent did. Whether to use it is an open question
below.

## Decisions

| Decision | Why |
|---|---|
| Capture commands with a bash `preexec`/`precmd` hook (bash-preexec) | cmux's events carry no command text (redacted by design); the shell is the only place it exists |
| macOS's stock bash 3.2 | It is what the tabs run. The hook is a few lines calling `griot`; all logic is in Rust |
| Name things generically (project, tab, source); cmux is the first identity source | Only "which project is this?" depends on cmux. Redaction, storage and summarising do not, so another source later is one more branch in `identity::resolve`, not a schema change |
| `griot record` writes straight to SQLite (WAL), no daemon | Many tabs write at once; nothing has to be kept alive; no command is lost if a daemon is down |
| Redact **before** writing | A secret in the database can leak through a summary or an export |
| An ignored project is never stored | Hidden-but-stored is a different, worse thing |
| Commands only, never terminal output | Output is costly and full of secrets; intent is clear from commands |
| Phases own summaries (and events, and seeds) | "Start a new phase" and "clear a phase" are single operations |
| `griot summarize` reads SQLite only | It must not need the cmux socket |
| Rust, SQLite via `rusqlite` (bundled), `clap` | Fast start for a hook that runs on every command |
| `Summarizer` trait, Anthropic and Ollama | A sensitive project can stay on a local model |
| Summaries record `model` and `prompt_version` | An old summary can be regenerated when the prompt improves |

## Architecture

```
 cmux workspace (one project)
 ┌──────────────────────────────────────────────┐
 │  tab 1 (bash)   tab 2 (bash)   tab 3 (agent*) │
 │      │              │              │          │
 │  preexec/precmd hooks         agent hooks*    │
 └──────┼──────────────┼──────────────┼──────────┘
        │  command, cwd, exit code, $CMUX_WORKSPACE_ID, $CMUX_SURFACE_ID
        ▼
 ┌──────────────────┐   ignored project ──► dropped
 │   griot record   │   secrets ──► redacted
 └────────┬─────────┘   unknown project ──► name via `cmux list-workspaces` (cached)
          ▼
 ┌────────────────────────────────────────────┐
 │ SQLite (WAL)                               │
 │ projects · phases · events · summaries ·   │
 │ seeds                                      │
 └────────┬───────────────────────────────────┘
          │  reads SQLite only
          ▼
 ┌─────────────────────────────┐    scheduled (daemon in a cmux tab) or manual
 │ griot summarize             │◄───
 │  1 segment by idle gap      │
 │  2 drop noise, collapse     │
 │  3 LLM → structured summary │──► Summarizer: Anthropic | Ollama
 └────────┬────────────────────┘
          ▼
 ┌─────────────────────────────┐
 │ griot seed (manual)         │──► blog-post seed (markdown)
 └─────────────────────────────┘

 * optional: agent activity, either from cmux's `agent.hook.*` events or from the
   agents' own hooks calling `griot record --kind agent-prompt` (#12)
```

Crates: `griot-core` (storage, redaction, recording, segmentation; no network),
`griot-llm` (the `Summarizer` trait and providers), `griot-cli` (the binary).
The shell integration lives in `shell/`.

**Identity.** `griot-core::identity::resolve` is the one place that knows about
cmux. It reads `$CMUX_WORKSPACE_ID` and `$CMUX_SURFACE_ID` and returns the
project (`cmux:<workspace id>`: ids carry their source, so a second source
cannot collide with cmux's) and the tab, or nothing, in which case `griot
record` does nothing. The project's name comes from `cmux list-workspaces`, once,
and is cached. Nothing else in `griot-core` mentions cmux. Another source (a tmux
session, the git root of the current directory) would be one more branch there;
none is planned for v1. The optional daemon is the other code that talks to cmux.

## Data model

- `projects(id, name, source, ignored, created_at)`: `id` is `<source>:<native id>`, for cmux `cmux:$CMUX_WORKSPACE_ID`, and `source` is `cmux`
- `phases(id, project_id, title, started_at, ended_at)`: `ended_at` NULL is the open phase
- `events(id, project_id, phase_id, tab_id, ts, kind, command, cwd, exit_code, duration_ms)`:
  `tab_id` is `$CMUX_SURFACE_ID` for cmux; `kind` is `command`, `agent-prompt` or
  `note`; `command` is already redacted
- `summaries(id, phase_id, window_start, window_end, text, model, prompt_version, created_at)`
- `seeds(id, phase_id, text, created_at)`

Deleting a phase cascades to its events, summaries and seeds. Migrations are
append-only.

## Summarising

1. **Segment** a phase's events: split on an idle gap (10 minutes by default).
   A phase belongs to one project, so there is no project change to split on.
   Open question: also on tab switches.
2. **Trim**: drop pure noise (`clear`, `pwd`, `exit`, `history`, bare `ls`/`cd`)
   but keep `ls -la <path>`, because a path is signal; collapse repeats.
3. **Summarise each segment** with a small model into
   `{goal, outcome, key_artifacts, confidence}`. Asking for the goal outright
   beats "summarise this".
4. **Roll up** into a phase narrative only on demand, from the segment
   summaries, never from summaries of summaries.

`griot note "decided X because Y"` adds a human annotation that the summary and
the seed weight heavily; the "why" is the part commands cannot show.

## CLI

```
griot record                          # called by the hook, not by hand
griot init bash [--rc FILE]           # print the snippet; with --rc, add it to FILE (e.g. ~/.extra)
griot project list | ignore | unignore
griot events [--project X] [--limit N]     # see what was recorded
griot summarize [--project X] [--since 2d]
griot list [--project X] [--phase N]
griot show <id> [--raw]               # --raw shows the events behind a summary
griot phase new "title" | list
griot clear [--project X] [--phase N] [--before DATE]
griot note "text"
griot seed [--project X] [--phase N] [--angle tutorial|journey|til]
griot export --format md
griot daemon                          # run inside a cmux tab
```

## Privacy and cost

- Redaction at write time: bearer tokens, `NAME=secret` assignments, password
  and token flags, known key prefixes, credentials in URLs, long high-entropy
  strings. Prefer a false positive to a leak.
- Only redacted commands reach a provider; keys come from the environment,
  never the database.
- Summarising runs only when there are new events, with a cap on calls per day.
- `griot project ignore` stops recording a project; `griot clear` deletes data.

## Stages

Issues, in the order to do them. Each is test-first; see `AGENTS.md`.

**Stage 1: collect.** Done when a day of real use produces clean, redacted data.

- [#2](https://github.com/gotofritz/griot/issues/2) Spike: confirm what cmux exposes
- [#3](https://github.com/gotofritz/griot/issues/3) Cargo workspace, SQLite schema and migrations
- [#4](https://github.com/gotofritz/griot/issues/4) Redaction of secrets before storage
- [#5](https://github.com/gotofritz/griot/issues/5) `griot record` and `griot init bash`
- [#6](https://github.com/gotofritz/griot/issues/6) Project and phase commands

**Stage 2: summarise.** Collect for a day or two first, so the segmenter is
tuned on real command history rather than guesses.

- [#7](https://github.com/gotofritz/griot/issues/7) Segmenter
- [#8](https://github.com/gotofritz/griot/issues/8) Summarizer trait, Anthropic and Ollama
- [#9](https://github.com/gotofritz/griot/issues/9) `griot summarize`, `list`, `show --raw`

**Stage 3: seeds and polish.**

- [#10](https://github.com/gotofritz/griot/issues/10) Scheduled summarising: `griot daemon`
- [#11](https://github.com/gotofritz/griot/issues/11) `griot seed` and `export`
- [#12](https://github.com/gotofritz/griot/issues/12) Optional: capture agent sessions

**Tooling**, any time:

- [#13](https://github.com/gotofritz/griot/issues/13) CI: Cargo workflow and pre-commit
- [#14](https://github.com/gotofritz/griot/issues/14) Validate and apply the GitHub Terraform

## Open questions

- Should the daemon subscribe to the event stream (`events.stream`, from inside a
  cmux tab) for tab focus time, workspace renames and agent-hook events? That
  would replace the `cmux list-workspaces` call in `record` and the per-agent
  hook snippets in #12. The alternative, reading `~/.cmuxterm/events.jsonl`,
  needs no socket but is best-effort.
- Split segments on tab switches, or keep interleaved tabs together? (#7)
- Capture agent sessions from cmux's `agent.hook.*` events, from the agents' own
  hooks, or from their logs? (#12)
- Is sending redacted commands to a hosted API acceptable for every project,
  or should some be pinned to a local model?

## Out of scope for v1

Terminal output, other shells than bash, other multiplexers, a TUI, syncing
between machines, and publishing anything: a seed is text for me to edit.
