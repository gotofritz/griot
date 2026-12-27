# Design

## Context

`record-commands` stores the events. The rules that matter here are in `AGENTS.md`: `summarize` reads SQLite only, and a summary records its model and prompt version.

## Goals / Non-Goals

**Goals:**
- Everything but the provider's own HTTP call can be tested without a network, with a fake model.

**Non-Goals:**
- A summary of a whole phase. That is a seed, in `write-seeds`.
- Running on a schedule, also in `write-seeds`.

## Decisions

**Split on time only, not on tabs.** The plan left this open. One piece of work often uses two tabs, an editor in one and tests in the other, and splitting there would cut it into fragments. The model gets each command's tab and folder, so it can tell two threads apart. Real data can change this: it is one function over a list of events.

**Ask for the goal outright**, as `{goal, outcome, key_artifacts, confidence}`, instead of asking for a summary. The prompt is a text file in the crate, with a version.

**A burst that may still be going on is left for the next run.** It would otherwise be summarised in halves.

**The provider is set in `~/.config/griot/config.toml`**, with an override for each project. There is no default provider: sending commands to someone else's machine, even redacted, is for the user to choose. The key comes from the environment (`ANTHROPIC_API_KEY`).

```toml
idle_minutes = 10
calls_per_day = 50

[model]
provider = "anthropic"
name = "..."

[projects."cmux:W1".model]
provider = "ollama"
name = "..."
```

**One cap, on the calls in a day.** It also limits a single run, so a second cap would add nothing. Calls are counted in the database.

**`summarize --redo`** makes the summaries of an older prompt version again, in place. Doing that without being asked would spend calls on every change to the prompt.

### Data model

- `summaries(id, phase_id, window_start, window_end, goal, outcome, key_artifacts, confidence, model, prompt_version, created_at)`
- `events` gets `summary_id`, which is NULL until a summary covers the event
- `calls(day, count)`

## Risks / Trade-offs

- [The model invents a goal] → It gives its confidence, and `griot show --raw` puts the commands beside the summary.
- [A secret that redaction missed is sent] → The same redaction protects the database. A sensitive project can use a local model.
- [The idle gap is a guess] → It is a setting, and is tuned on real commands before this is merged.
