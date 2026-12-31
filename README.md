# griot

A prototype that records what you do in your terminal and turns it into stories.
Built for [cmux](https://cmux.com), where a workspace is a project: cmux is used
only to tell which project a command belongs to, so the rest is not tied to it.

griot records the commands you run, asks an LLM what you were trying to do,
keeps those summaries per phase of a project, and on request rolls a phase up
into a blog-post seed. A griot is a West African oral historian; this one
remembers your terminal.

> **Status: planning.** Nothing below is built yet. The design is in
> [`openspec/changes/`](openspec/changes/), as three changes to build in order:
> `record-commands`, `summarize-phases` and `write-seeds`.

## How it will work

```
bash tab ─ preexec/precmd ─► griot record ─► SQLite ◄─ griot summarize ─► LLM
  (cmux: CMUX_WORKSPACE_ID)                    ▲                            │
                                               └──────── summaries ◄────────┘
                                                              └─► griot seed
```

- **Record.** A bash hook sends each command to `griot record`. cmux's event
  stream reports structure and agent activity but redacts text, so command text
  has to come from the shell; cmux says which workspace and tab it came from.
  Secrets are redacted before anything is written, and ignored projects are
  never stored.
- **Summarise.** On a schedule or by hand, bursts of commands become short
  summaries of intent, such as "looking for where OpenCode keeps its config".
- **Seed.** By hand, a phase's summaries become a blog-post seed.

Planned commands: `project ignore`, `phase new`, `list`, `show`, `clear`,
`summarize`, `seed`. The specs of the three changes
describe them all.

## Development

A Cargo workspace (`crates/griot-core`, `griot-llm`, `griot-cli`) once the
first code lands. Needs a stable Rust toolchain, `jq` and a C compiler.

```bash
make help     # every target
make qa       # formatting, clippy, tests, hook tests
```

[CONTRIBUTING.md](CONTRIBUTING.md) says how to report a problem or send a change.

Work is test-first. Read [`AGENTS.md`](AGENTS.md) before changing anything: it
has the workflow, the branch and commit rules, and the invariants that are easy
to break.

## Licence

MIT, see [`LICENSE`](LICENSE).
