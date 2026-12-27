# Design

## Context

`summarize-phases` makes the summaries, and chooses the model, which seeds use too.

## Goals / Non-Goals

**Goals:**
- The daemon is a convenience. Without it nothing is lost, and everything can be done by hand.

**Non-Goals:**
- Publishing. A seed is a text for the user to edit.
- The git branch and ports of a workspace (`sidebar_state`), which #10 asks for. The plan has nowhere to keep them and nothing that reads them.
- cmux's event stream. It would tell the daemon about renamed workspaces and agents, but nothing here needs either.

## Decisions

**A seed is made from the summaries of the bursts, every time**, never from another seed or a summary of summaries, which would lose a little more each time.

**A note is an event**, so it belongs to a phase, is redacted, and is deleted with it, with no new code. It goes to the model in full and apart from the commands, for the burst it falls in and for the seed. It neither starts nor ends a burst.

**The daemon is a loop with a sleep**, without an async runtime. It calls the same function as `griot summarize`.

**The daemon runs in a cmux tab**, because cmux's socket admits nothing else. It is the only code besides `identity` that talks to cmux.

### Data model

- `seeds(id, phase_id, angle, text, model, prompt_version, created_at)`

## Risks / Trade-offs

- [A long phase does not fit in one request] → The summaries are short. When they still do not fit, griot says so and names `--phase`, instead of cutting the phase without a word.
- [The daemon spends the day's calls before the user wants a seed] → Seeds count towards the same limit. It is a setting.
