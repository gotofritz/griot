# Proposal

> Not accepted yet. The third of three changes that together are griot v1. It needs `summarize-phases`.

## Why

The summaries are there to be written about. A phase such as "I started working with OpenCode" should become a first text to edit, and the summaries should be there without having to remember to make them.

## What Changes

- `griot note` records why something was done, which commands cannot show.
- `griot seed` turns a phase's summaries and notes into a blog-post seed. `griot export` writes them out as Markdown.
- `griot daemon`, left running in a cmux tab, summarises on a schedule.

## Capabilities

### New Capabilities

- `notes`: the user's own remarks in a phase
- `seeds`: turning a phase into a text, and exporting it
- `scheduled-summaries`: the daemon

### Modified Capabilities

None.

## Impact

- `griot-core`: a migration for `seeds`, and events of the kind `note`
- `griot-llm`: a second prompt
- `griot-cli`: `note`, `seed`, `export` and `daemon`
- Issues #10 and #11. Recording what is asked of coding agents (#12) stays an issue: it is optional, and nothing here needs it
