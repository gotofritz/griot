# Proposal

> Not accepted yet. The first of three changes that together are griot v1.

## Why

I keep several terminal tabs for each project in cmux, one workspace a project, and forget why I did things. Nothing can be summarised before the commands are collected, and they have to be collected without getting in the way of the shell and without storing a secret.

## What Changes

- A bash hook sends each command typed in a cmux terminal to `griot record`, which stores it in SQLite with its folder, exit code and duration.
- Secrets are redacted before anything is stored.
- A project can be ignored, and is then not stored at all.
- A project's history is divided into phases. Commands list projects, phases and events, start a phase and delete data.

It is done when a day of real use gives clean, redacted data.

## Capabilities

### New Capabilities

- `project-identity`: which project and tab a command belongs to
- `secret-redaction`: what is taken out of a command before it is stored
- `command-recording`: what `griot record` stores, and how it stays out of the way
- `bash-integration`: the hook that `griot init bash` prints or adds to a file
- `projects-and-phases`: ignoring projects, starting phases, looking at events and deleting data

### Modified Capabilities

None.

## Impact

- The first code: the Cargo workspace, with `griot-core` and `griot-cli`, and `shell/`
- New dependencies: `rusqlite` (bundled SQLite), `clap`, `anyhow`, and `assert_cmd` for the tests
- Issues #2 to #6
