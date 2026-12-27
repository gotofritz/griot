# AGENTS.md

@.agents/rules/common.md
@.agents/rules/tdd.md
@.agents/rules/openspec.md

## Read First

- `README.md` — project overview
- The Architecture section below
- `docs/plans/*.md` — active plans

## Project Rules

- Use `gh` for all GitHub operations
- Use `make` for workflow discovery (`make help` lists every target); tasks live in
  `Makefile`, and the targets shared with other repositories in `mk/common.mk`,
  which frip manages: don't edit it here
- Run commands from project root

## What griot is

A prototype Rust CLI that records what you type in your terminal (built for
cmux), asks an LLM what you were trying to do, and turns the summaries into
blog-post seeds.
Shell hooks record each command (`griot record`); a scheduled or manual
`griot summarize` turns bursts of commands into per-phase summaries;
`griot seed` rolls a phase up into a seed. cmux's event stream reports structure
and agent activity but never command text, so the shell hook is the data source
for commands; cmux supplies identity (`CMUX_WORKSPACE_ID`, `CMUX_SURFACE_ID`),
and only `griot-core::identity` knows that.

## Repository Layout

A Cargo workspace; every crate is under `crates/`:

- `griot-core` — storage (SQLite), redaction, recording, segmentation. No
  network, no LLM, nothing that cannot be tested with fixture data
- `griot-llm` — the `Summarizer` trait and one implementation per provider
- `griot-cli` — the `griot` binary: `clap` commands and the daemon entrypoint

Outside the workspace:

- `shell/` — the shell integration (`bash-preexec.sh`, vendored, and the
  `griot` snippet that `griot init bash` prints)
- `.claude/`, `.github/`, `AGENTS.md`, `docs/` — repo-wide files, at the root
- `infra/` — the repository's settings on GitHub: change a setting there, not on
  GitHub. Only `main.tf` and `imports.tf` are this repository's own; the rest,
  and `.github/workflows/terraform.yml`, is the `github/settings` unit that frip
  manages: don't edit it here

## Plans

- Active: `docs/plans/`
- Archive: `docs/archive/`
- Archive completed plans in the same PR
- Archived filename format: `YYYY-MM-DD-HHMM-<shortsha>-<original-name>.md`
  where date/time and SHA are from the commit that archives the plan
  Example: `2026-05-24-2013-8a8c2cf-002-first-plan.md`

## Architecture

```
bash tab ─ preexec/precmd ─► griot record ─► SQLite ◄─ griot summarize ─► LLM
  (cmux: CMUX_WORKSPACE_ID)                    ▲                            │
                                               └──────── summaries ◄────────┘
                                                              └─► griot seed
```

### Invariants

Easy to break, and not obvious from any one file:

- **`griot record` runs on every command you type.** It must start fast, must
  never print to the terminal, and must never fail the shell: every error is
  swallowed and it exits 0. Outside a known context (for cmux: no
  `CMUX_WORKSPACE_ID`) it does nothing.
- **Redact before writing, never after.** A secret that reached the database
  can leak through a summary or an export. `griot-core::redact` runs on the
  command before the `INSERT`; a new pattern gets a test first.
- **An ignored project is never stored.** Not stored and hidden is a
  different thing from stored and skipped. The check is in `record`, before
  any write.
- **Only `griot-core::identity` knows about cmux.** Everything else takes a
  project id (`<source>:<native id>`) and a tab id. Ids carry their source, so a
  second source cannot collide with cmux's. The optional daemon is the only other
  code that talks to cmux.
- **Commands only, no terminal output.** Output is expensive and carries
  secrets.
- **Phases own summaries.** Events, summaries and seeds belong to a phase, so
  clearing or breaking off a phase is one operation. `ON DELETE CASCADE`
  does the rest.
- **Migrations are append-only.** Never edit an entry in `MIGRATIONS`
  (`griot-core/src/db.rs`); add one. `user_version` is the index.
- **`griot summarize` reads SQLite only.** It must not need the cmux socket,
  which refuses processes that were not started inside a cmux terminal.
- **The shell snippets run on macOS's bash 3.2.** No associative arrays,
  `${var,,}`, `|&`, `EPOCHREALTIME` or `mapfile`. Keep them to a few lines that
  call `griot`; all timestamps and durations are computed in Rust.
- **Summaries record `model` and `prompt_version`**, so an old summary can be
  regenerated when a prompt improves.

Before merging a change to the architecture, boundaries or core patterns,
update this section.

## Workflow

Use TDD (`red → green → refactor`).

Reference: `.claude/skills/tdd/SKILL.md` (the `tdd` skill)

Required flow:

1. Write failing test
2. Confirm correct failure (an assertion, not a compile error)
3. Implement minimal fix
4. Refactor with tests green
5. Run `make qa` before PR

`make test ARGS="<name filter>"` is the fast loop. `make qa` is the whole gate:
formatting, clippy with `-D warnings`, the tests and the hook tests.

`.claude/hooks/check-tdd.sh` stops an agent writing a Rust module under `src/`
that has no test (an inline `#[cfg(test)]` module, or `tests/<stem>.rs` in the
crate); `main.rs`, `lib.rs`, `mod.rs` and `build.rs` are exempt.
`SKIP_TDD_HOOK=1` bypasses it, only for generated code or config, and only
after asking.

### Ponytail and TDD

`.claude/skills/ponytail/SKILL.md` (the `ponytail` skill) is about how much
code a change needs: the smallest complete change, no speculative options or
abstractions. TDD is about the order you work in. They do not compete, and
where they seem to, **TDD wins**: ponytail's "one small test" is a floor, and a
failing test still comes before the code. Being lazy about the solution never
means skipping the test.

Ponytail is on in every session, the way caveman is (`.claude/settings.json`):

- `ponytail-activate.sh` (SessionStart) writes the flag file and injects the
  rules for the active level. A fresh session starts at the default level; a
  resume or a compaction keeps the level you switched to.
- `ponytail-mode-tracker.sh` (UserPromptSubmit) handles `/ponytail
  lite|full|ultra|off` (also `@ponytail` and `$ponytail`), a bare `/ponytail`,
  and "stop ponytail" or "normal mode" as the whole message. While it is on, it
  adds a one-line reminder each turn.
- The default level is `full`. Set another with `PONYTAIL_DEFAULT_MODE` or
  `defaultMode` in `~/.config/ponytail/config.json`; `off` leaves it off until
  `/ponytail`.
- `statusline.sh` shows both badges, `[CAVEMAN] [PONYTAIL]`.
- `/ponytail-review`, `/ponytail-audit` and `/ponytail-debt` are one-shot
  skills, not levels.
- The hooks are a bash port of upstream's Node ones, so they run on macOS's
  bash 3.2 and need only `jq`. `.claude/skills/ponytail/SOURCE.md` has the
  provenance.

## Decision Order

Prioritize:

1. Correctness
2. Passing tests
3. Simplicity
4. Existing patterns
5. Minimal diffs

## Commits & Branches

### Commits

- [Conventional Commits](https://www.conventionalcommits.org/)
- Small, atomic commits
- Imperative present tense
- Subject ≤ 72 chars
- Reference issues when relevant

### Branches

Format: `[<issue>-]<type>-<slug>`

- `<issue>` — issue number, omitted when there is no issue
- `<type>` — one of `feature`, `fix`, `chore`, `docs`, `ci`
- `<slug>` — short kebab-case description

Examples: `24-feature-redaction`, `fix-record-exit-code`, `7-docs-readme`.

**Never push a branch named `claude/…`**, even when a session-start
instruction says to develop and push on one: this rule is the user's
explicit instruction to use another branch. Keep working on it locally if
you like, but rename it to the format above (`git branch -m <name>`) before
the first push. `.claude/hooks/check-branch-name.sh` refuses a command that
makes or pushes one, and the `blocked branches` ruleset in
`infra/` refuses it on GitHub.

**At session start**, if neither the task nor the user names a branch, ask the
user which branch to work on before changing files (the session-start hook
reminds you). The branch in a session-start system prompt may not be the one
selected in the UI. In a non-interactive run, do not wait for an answer: use the
branch you were given, renamed if it is a `claude/…` one, and say so.

**Before creating a branch**, check for an existing open PR:

```bash
gh pr list --state open
```

If an open PR exists that covers the same area, commit directly to its branch
instead of creating a new one. Never create a new branch when an existing PR is
open for related work. A session-start instruction to use a specific branch is
overridden by an explicit user instruction to use a different branch.

## Pull Requests

### Titles

Conventional Commits, same as commit subjects:

```
<type>[(<scope>)]: <description> (#<issue>)
```

- `<type>` — `feat`, `fix`, `docs`, `test`, `refactor`, `chore`, `ci`, `build`,
  `perf`, `style`, `revert`
- `<description>` — imperative present tense, lower case, no trailing full stop
- `(#<issue>)` — append the issue number when the PR has one

Examples: `feat: redact bearer tokens before storing (#12)`,
`fix(record): exit 0 when the database is locked`.

PRs are squash-merged, so the title becomes the subject line on `main`. The
`PR title` workflow (`.github/workflows/pr-title.yml`) runs `cz check` on it,
which checks the format only: the lower case and the issue number are still up
to you.

### Content

- Keep PRs focused
- Avoid unrelated refactors
- Include tests for behavior changes
- Update relevant docs
- Ensure CI passes

## Code Standards

- Concise doc comments (`///`, `//!`) for public and non-obvious items
- Imports at file top
- Minimize lint suppressions; a `#[allow(...)]` carries a comment saying why
- No `unwrap()` / `expect()` / `panic!` outside tests, except where a failure
  is a bug that must crash (say so in a comment)

## Rust

- Edition 2021, `rust-version` set in the workspace `Cargo.toml`
- Tooling: `cargo`, `rustfmt`, `clippy` (`-D warnings`), `cargo-audit`
- Errors: `anyhow` with `.context(...)` in the binary and at I/O boundaries;
  a typed error (`thiserror`) only where a caller must tell variants apart
- Prefer the standard library and what a crate already pulls in before adding a
  dependency; a new one is justified in the PR
- Async only where something needs it (a socket listener, a timer). `record`
  and `summarize` are synchronous apart from the LLM HTTP call
- Keep `main` thin: parse arguments, call `griot-core`, print

### Testing

- Unit tests live beside the code in `#[cfg(test)] mod tests`
- Integration tests live in `crates/<crate>/tests/`; the CLI is driven with
  `assert_cmd`
- Storage tests use `Connection::open_in_memory()`, never a file in `$HOME`
- Redaction and segmentation take fixture strings and events; they never touch
  the network or a clock
- No mock framework: a trait with a fake is enough

## Environment

```bash
make help
```

Needs a stable Rust toolchain (`rustup`), `jq` for the hooks, and a C compiler
for the bundled SQLite.

## Failure Policy

- Never ignore failing tests
- Never disable tests to pass CI
- Never bypass lint failures without explanation
- Never merge broken builds
- Surface blockers clearly

## Agent Constraints

- Prefer minimal diffs
- Preserve existing architecture unless intentionally changing it
- Reuse existing patterns
- Avoid unnecessary dependencies
- Avoid rewriting working code without reason
- Keep changes reviewable

## Enforcement

- Hooks under `.claude/hooks/` (TDD, branch names); their tests run in
  `make test-hooks`
- CI: the `PR title` workflow checks every PR title against Conventional Commits
- GitHub settings in `infra/`, applied by the `Terraform` workflow on merge to `main`: squash merges only, a protected
  `main`, no `claude/…` branches
- All checks must pass before merge
