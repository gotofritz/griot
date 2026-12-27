# Spec Delta

## Purpose

Decides which language model reads the commands and what it is given, so that nothing is sent anywhere without the user having chosen it.

## ADDED Requirements

### Requirement: Choosing a model
griot SHALL use the provider and model in its configuration file, `anthropic` or `ollama`, and a project's own when the file has one. Without either it SHALL send nothing, fail, and say what to add to the file.

#### Scenario: Nothing set up
- **WHEN** the user runs `griot summarize` with no configuration file
- **THEN** it fails, says what to write and where, and calls nobody

#### Scenario: Project on a local model
- **WHEN** the default is `anthropic`, and `luthor` is set to `ollama`
- **THEN** the commands of `luthor` are only sent to Ollama on this machine

#### Scenario: Unknown provider
- **WHEN** the file names another provider
- **THEN** it fails, and names the two there are

### Requirement: Keys
The key SHALL come from the environment. griot SHALL NOT store it, print it, or read it from the configuration file.

#### Scenario: Key missing
- **WHEN** the provider is `anthropic` and `ANTHROPIC_API_KEY` is not set
- **THEN** it fails, and names the variable

### Requirement: What is sent
griot SHALL send a model only what is stored: the redacted commands, with their folders, tabs, times and exit codes.

#### Scenario: Redacted command
- **WHEN** a burst holds a command whose token was redacted
- **THEN** the request holds the command as stored

### Requirement: The answer
A model SHALL give a goal, an outcome, the key artifacts and its confidence. When griot cannot read the answer it SHALL ask once more, and then report the failure and go on with the next burst.

#### Scenario: Unreadable once
- **WHEN** the first answer cannot be read, and the second can
- **THEN** the burst is summarised from the second

#### Scenario: Unreadable twice
- **WHEN** both answers cannot be read
- **THEN** the burst has no summary, the failure is reported, and the next run tries it again
