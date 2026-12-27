# Spec Delta

## Purpose

Keeps what each burst of commands was for, and lets the user judge it against the commands themselves.

## ADDED Requirements

### Requirement: Making summaries
`griot summarize` SHALL summarise each burst that has no summary yet, of one project with `--project` and otherwise of every project that is not ignored, and only what is newer than `--since`, such as `2d`, when it is given. It SHALL store with each summary the model and the prompt's version.

#### Scenario: New bursts
- **WHEN** a phase has two bursts with a summary and one without
- **THEN** one summary is made

#### Scenario: Nothing new
- **WHEN** every burst has a summary
- **THEN** no model is called, and griot says that there is nothing new

#### Scenario: Outside cmux
- **WHEN** the user runs it in a terminal that is not cmux's
- **THEN** it works the same

#### Scenario: Since
- **WHEN** one burst is three days old and one is from today, and the user runs `griot summarize --since 2d`
- **THEN** only today's is summarised

### Requirement: Work still going on
griot SHALL NOT summarise a burst that may still be going on: its last command is newer than the idle gap, and its phase is open. It SHALL say that it left it for later.

#### Scenario: Just typed
- **WHEN** the last command was a minute ago
- **THEN** its burst is left out, and griot says so

#### Scenario: Phase closed
- **WHEN** the last command was a minute ago, and the user has started a new phase since
- **THEN** the burst is summarised

### Requirement: Limit on calls
griot SHALL call models at most `calls_per_day` times in a day, 50 unless the file says otherwise. When it reaches the limit it SHALL stop, keep the summaries it has, and say how many bursts are left.

#### Scenario: Limit reached
- **WHEN** the limit is 50, 48 calls were made today and five bursts are new
- **THEN** two are summarised, and griot says that three are left

### Requirement: Showing summaries
`griot list` SHALL show a project's summaries, of one phase with `--phase`, each with its id, its time and its goal. `griot show <id>` SHALL show the whole summary, and with `--raw` also the commands behind it.

#### Scenario: List
- **WHEN** a phase has three summaries
- **THEN** three lines are shown, the newest last

#### Scenario: Raw
- **WHEN** the user runs `griot show 12 --raw`
- **THEN** the summary is followed by the commands it covers, those left out as noise too

#### Scenario: Unknown id
- **WHEN** there is no summary 99
- **THEN** `griot show 99` fails and says so

### Requirement: Redoing summaries
`griot summarize --redo` SHALL also make again the summaries of an older prompt version, and put each in the place of the old one. Without `--redo` they SHALL stay.

#### Scenario: Newer prompt
- **WHEN** three summaries are of prompt version 1, the current one is 2, and the user runs `griot summarize --redo`
- **THEN** there are still three, of version 2

#### Scenario: New one fails
- **WHEN** the model fails for one of them
- **THEN** the old summary stays
