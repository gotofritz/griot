# Design

## Context

There is no code yet. The architecture and its rules are in `AGENTS.md`.

### What cmux gives us

From cmux's CLI reference, and `docs/events.md` in [manaflow-ai/cmux](https://github.com/manaflow-ai/cmux) at `1d4e812` (2026-12-02).

- **Environment.** Every cmux terminal has `CMUX_WORKSPACE_ID` and `CMUX_SURFACE_ID`.
- **A control API**, on a Unix socket (`/tmp/cmux.sock` or `$CMUX_SOCKET_PATH`) and in the `cmux` command. By default it admits only processes started inside a cmux terminal, so a launchd job cannot use it.
- **An event stream**, `cmux events`: windows, workspaces, panes, focus, notifications and agent hooks. It never has the command line a shell ran: text is redacted to a length. Confirmed by hand on 0.65.2 (2026-12-02): it shows a workspace being selected and a pane being split, and nothing typed into a terminal.

So the shell is the only source of commands. Still to confirm on the installed version: that both variables are set in a stock bash tab, that the workspace id is the one `cmux list-workspaces --json` returns, and that command's field names (#2).

## Goals / Non-Goals

**Goals:**
- Lose no command when many tabs write at once, with nothing to keep running.
- Keep cmux in one place, so that another source later is one more branch there.

**Non-Goals:**
- Terminal output, which is costly and full of secrets.
- Other shells, other multiplexers, a TUI, syncing between machines.
- The event stream. Nothing in v1 needs it.

## Decisions

**`griot record` writes straight to SQLite**, in WAL mode with a busy timeout. A daemon would be one more thing to keep alive, and a command would be lost while it is down.

**A bash `preexec`/`precmd` hook, with bash-preexec vendored.** The snippet is a few lines that call `griot`: the preexec hook takes a start time from `griot`, and the precmd hook passes it back with the exit code. macOS's bash 3.2 has no clock with milliseconds, so Rust computes every time and duration.

**`record` runs in the background of the shell**, so that the prompt does not wait for it. The time it adds to a command is measured and put in the pull request.

**A command that starts with a space is not recorded.** That is how bash users keep a command out of their history (`HISTCONTROL=ignorespace`). bash-preexec takes `ignorespace` out of `HISTCONTROL`, because it reads the command from the history, so without this rule griot would store exactly what was meant to be private. The command does stay in bash's own history, which the user guide has to say.

**`identity::resolve` is a pure function over the environment.** It returns the project and tab, or nothing. A project's id carries its source (`cmux:<workspace id>`). The name comes from `cmux list-workspaces --json` once, when a project is first seen, and is stored.

**Redaction is a pure function over a string**, run before the `INSERT`. It prefers a false positive to a leak.

**Paths.** The database is `~/.local/share/griot/griot.db`, or `$GRIOT_DB`, which the tests use.

### Data model

- `projects(id, name, source, ignored, created_at)`: `id` is `<source>:<native id>`
- `phases(id, project_id, title, started_at, ended_at)`: `ended_at` is NULL for the open phase, and a partial unique index allows one for each project
- `events(id, project_id, phase_id, tab_id, ts, kind, command, cwd, exit_code, duration_ms)`: `kind` is `command`, or `note` from the change `write-seeds`

`summaries` and `seeds` come with the changes that use them. Deleting a phase deletes what belongs to it, with `ON DELETE CASCADE`. The migrations are an append-only list, with `user_version` as the index.

## Risks / Trade-offs

- [A secret in a form that no pattern knows is stored] → Long random strings are redacted whatever they are called, `griot events` shows what was stored, and `griot clear` deletes it. A new pattern gets a test first.
- [An error in `record` goes unseen, because it says nothing] → `griot events` shows at once when nothing arrives.
- [cmux's variables or field names are not what its documents say] → The first task checks them, before any code depends on them.
