# Spec Delta

## Purpose

Stores each command typed in a project, without ever slowing, disturbing or breaking the shell it was typed in.

## ADDED Requirements

### Requirement: What is stored
`griot record` SHALL store one event for each command: the redacted command, its project, tab and open phase, the time it started, its folder, exit code and duration. It SHALL NOT store what the command prints.

#### Scenario: Command that fails
- **WHEN** `cargo test` runs for two seconds in `~/src/griot` and exits with 101
- **THEN** the event has the command, the folder, the exit code 101 and about 2,000 milliseconds

#### Scenario: Many tabs
- **WHEN** twenty tabs each record a command at the same moment
- **THEN** twenty events are stored

### Requirement: Silence
`griot record` SHALL print nothing and exit with 0, whatever goes wrong.

#### Scenario: Database locked
- **WHEN** the database stays locked for longer than griot waits
- **THEN** nothing is printed, and the exit code is 0

#### Scenario: Database damaged
- **WHEN** the database cannot be opened
- **THEN** nothing is printed, and the exit code is 0

#### Scenario: Wrong arguments
- **WHEN** `griot record` is run with an argument it does not know
- **THEN** nothing is printed, and the exit code is 0

### Requirement: Commands outside a project
`griot record` SHALL do nothing for a command that has no project.

#### Scenario: Terminal outside cmux
- **WHEN** a command runs in a terminal without `CMUX_WORKSPACE_ID`
- **THEN** nothing is stored, and no database is created

### Requirement: Commands left out
griot SHALL NOT store an empty line, a command that runs `griot` itself, or a command that starts with a space.

#### Scenario: Griot itself
- **WHEN** `griot events` is typed
- **THEN** no event is stored

#### Scenario: Private command
- **WHEN** a command is typed with a space in front
- **THEN** no event is stored, whatever `HISTCONTROL` says

### Requirement: Ignored projects
griot SHALL store nothing about a command in an ignored project.

#### Scenario: Command in an ignored project
- **WHEN** a project is ignored and a command runs in it
- **THEN** no event is stored
