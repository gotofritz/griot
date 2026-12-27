# Spec Delta

## Purpose

Makes the summaries without the user having to ask for them, for as long as a cmux tab is left open for it.

## ADDED Requirements

### Requirement: Running on a schedule
`griot daemon` SHALL do what `griot summarize` does, every 30 minutes or `--every`, until it is stopped. A failure SHALL be printed, and SHALL NOT stop it.

#### Scenario: Something new
- **WHEN** 30 minutes have passed and a burst has ended
- **THEN** it is summarised

#### Scenario: Nothing new
- **WHEN** 30 minutes have passed and nothing is new
- **THEN** no model is called

#### Scenario: Failure
- **WHEN** the model cannot be reached
- **THEN** the failure is printed, and it tries again at the next time

### Requirement: Two at once
griot SHALL NOT make two summaries of one burst when `griot summarize` runs at the same time as the daemon.

#### Scenario: Both
- **WHEN** the daemon and `griot summarize` start together, with one new burst
- **THEN** it has one summary

### Requirement: Showing it in cmux
The daemon SHALL show in cmux's sidebar when it last ran, and send a notification when it made summaries. When cmux refuses, it SHALL go on without.

#### Scenario: Summaries made
- **WHEN** a run makes two summaries
- **THEN** cmux shows one notification that says so

#### Scenario: Outside cmux
- **WHEN** the daemon runs in another terminal
- **THEN** it summarises the same, and says once that it cannot use cmux
