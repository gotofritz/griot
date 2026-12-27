# Proposal

> Not accepted yet. The second of three changes that together are griot v1. It needs `record-commands`, and a day or two of real commands.

## Why

A list of commands does not say what they were for. Six commands that look around `~/.config/opencode` are one piece of work: finding where OpenCode keeps its config. That is what should be kept.

## What Changes

- griot splits a phase's commands into bursts of related work, and asks a language model for the goal of each one.
- `griot summarize` does this by hand for what is new. `griot list` and `griot show` show the summaries, and the commands behind one.
- The model is Anthropic's, or a local one through Ollama, and a project can be kept on the local one. Until one is set up, nothing leaves the machine.

## Capabilities

### New Capabilities

- `segmentation`: how commands become bursts
- `summarizer-models`: which model is asked, what it is sent, and what it answers
- `summaries`: making, showing and redoing summaries

### Modified Capabilities

None.

## Impact

- New crate `griot-llm`; `griot-core` gets the segmentation, and a migration for `summaries`
- New dependencies: an HTTP client, `serde` and `toml`
- A new file, `~/.config/griot/config.toml`
- Issues #7 to #9
