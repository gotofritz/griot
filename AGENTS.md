# AGENTS.md

Read these first. They apply here, and frip manages them: don't edit them in this
repository.

@.agents/rules/common.md
@.agents/rules/tdd.md
@.agents/rules/openspec.md
@.agents/rules/rust.md
@.agents/rules/cli.md

## Architecture

A prototype Rust command that records what you type in your terminal, asks an LLM what
you were trying to do, and turns the summaries into blog-post seeds. No code yet: this
is the target. v1 is three changes in `openspec/changes/`, to build in this order:
`record-commands`, `summarize-phases`, `write-seeds`. Read only the one you work on.

```
bash tab ─ preexec/precmd ─► griot record ─► SQLite ◄─ griot summarize ─► LLM
  (cmux: CMUX_WORKSPACE_ID)                    ▲                            │
                                               └──────── summaries ◄────────┘
                                                              └─► griot seed
```

A Cargo workspace, with the shell integration beside it:

```
crates/griot-core/   storage (SQLite), redaction, recording, segmentation; no network, no LLM
crates/griot-llm/    the Summarizer trait, and one implementation for each provider
crates/griot-cli/    the griot binary: clap commands, the daemon's entry point
shell/               bash-preexec.sh, vendored, and the snippet griot init bash prints
```

Easy to break, and not obvious from any one file:

- **`griot record` runs on every command you type.** It starts fast, prints nothing, and
  never fails the shell: it swallows every error and exits 0. Outside a known context
  (for cmux: no `CMUX_WORKSPACE_ID`) it does nothing.
- **Redact before the `INSERT`, never after.** A secret in the database can leak through
  a summary or an export.
- **An ignored project is never stored**, not stored and hidden. `record` checks before
  any write.
- **Commands only, no terminal output.** Output is expensive and carries secrets.
- **Only `griot-core::identity` knows about cmux**, and the optional daemon. Everything
  else takes a project id (`<source>:<native id>`) and a tab id.
- **The shell hook is the only source of command text.** cmux's event stream never has it.
- **`griot summarize` reads SQLite only.** The cmux socket refuses a process that was not
  started inside a cmux terminal.
- **Events, summaries and seeds belong to a phase**, with `ON DELETE CASCADE`, so clearing
  or breaking off a phase is one operation.
- **Migrations are append-only.** Never edit an entry in `MIGRATIONS`
  (`griot-core/src/db.rs`); add one. `user_version` is the index.
- **A summary records its `model` and `prompt_version`**, so that it can be made again.
- **The shell snippets run on macOS's bash 3.2**: no associative arrays, `${var,,}`, `|&`,
  `EPOCHREALTIME` or `mapfile`. They only call `griot`; Rust computes every time and
  duration.

Before merging a change to the architecture, boundaries or core patterns, update this
section.

## Only here

- Synchronous, apart from the LLM's HTTP call and a socket listener.
- Unit tests in `#[cfg(test)] mod tests` beside the code, integration tests in
  `crates/<crate>/tests/`. Redaction and segmentation take fixture strings and events.
- A test names the scenario it covers in a comment above it, `<area>#<scenario>`, in lower
  case with hyphens: `// @openspec secret-redaction#long-path`. Nothing checks it yet.
- `docs/archive/` holds the plan from before OpenSpec. History only.
- Building needs a C compiler, for the bundled SQLite.
- frip manages `mk/`, `infra/` except `main.tf` and `imports.tf`, and the workflows
  `pr-title.yml` and `terraform.yml`: don't edit them here. This repository's own make
  targets go in `Makefile`.
- The repository's settings are in `infra/main.tf` (Terraform): change them there, not on
  GitHub. A PR that touches it gets a plan, and the merge to `main` applies it.
