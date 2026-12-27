# Spec Delta

## Purpose

Lets the user decide what is kept: which projects are recorded, where one phase of work ends and the next starts, and what is deleted.

## ADDED Requirements

### Requirement: Naming a project
A command SHALL take a project by its id, or by the start of its name when only one project fits. Without `--project` it SHALL use the project of the terminal it runs in, and fail with a message that names `--project` when there is none.

#### Scenario: Start of a name
- **WHEN** the projects are `griot` and `luthor`, and the user runs `griot events --project lu`
- **THEN** the events of `luthor` are shown

#### Scenario: Two that fit
- **WHEN** the projects are `luthor` and `luthor-ios`, and the user names `lut`
- **THEN** the command fails and lists both

#### Scenario: Whole name
- **WHEN** the user names `luthor`
- **THEN** `luthor` is meant, and not `luthor-ios`

#### Scenario: No project here
- **WHEN** the user runs `griot events` outside cmux, without `--project`
- **THEN** it fails, and says to use `--project`

### Requirement: Listing projects
`griot project list` SHALL show each project with its id, its name, its number of events, and whether it is ignored.

#### Scenario: Ignored project
- **WHEN** one of two projects is ignored
- **THEN** both are listed, and that one is marked

### Requirement: Ignoring a project
`griot project ignore` SHALL stop the recording of a project, and `unignore` SHALL start it again. When the project has data, `ignore` SHALL ask whether to delete it. Without a terminal it SHALL need `--delete-data` or `--keep-data`, and otherwise fail and change nothing.

#### Scenario: Data kept
- **WHEN** the user ignores a project with events and answers no
- **THEN** the project is ignored, and its events are still there

#### Scenario: Data deleted
- **WHEN** the user ignores a project with events and answers yes
- **THEN** the project is ignored, and its events and phases are gone

#### Scenario: Script
- **WHEN** `griot project ignore luthor` runs without a terminal, and the project has events
- **THEN** it fails, names both flags, and the project is not ignored

#### Scenario: Recorded again
- **WHEN** the user runs `griot project unignore luthor`
- **THEN** the next command in it is stored

### Requirement: Phases
Every event SHALL belong to a phase, and a project SHALL have at most one open phase. The first event of a project without one SHALL open a phase with no title. `griot phase new "<title>"` SHALL close the open phase and open another, and `griot phase list` SHALL show a project's phases with their number, title and dates.

#### Scenario: First command
- **WHEN** the first command of a project is recorded
- **THEN** the project has one open phase, with no title, that holds it

#### Scenario: New phase
- **WHEN** the user runs `griot phase new "Port to Rust"`, and then a command
- **THEN** the phase before is closed, and the command is in `Port to Rust`

#### Scenario: List
- **WHEN** a project has a closed and an open phase
- **THEN** both are listed, the open one marked

### Requirement: Looking at events
`griot events` SHALL show a project's events as they are stored, the newest last, the last 50 of them or `--limit`.

#### Scenario: Limit
- **WHEN** a project has 80 events and the user runs `griot events --limit 10`
- **THEN** the 10 newest are shown, in the order they were typed

### Requirement: Deleting data
`griot clear` SHALL delete a project's data: all of it, one phase with `--phase`, or what is older than a day with `--before`. It SHALL say how much it will delete and ask first, unless it has `--yes`. Without a terminal and without `--yes` it SHALL fail and delete nothing. The project and its ignored state SHALL stay.

#### Scenario: One phase
- **WHEN** the user runs `griot clear --phase 2` and agrees
- **THEN** phase 2 and everything in it are gone, and the other phases are as they were

#### Scenario: Before a day
- **WHEN** the user runs `griot clear --before 2026-12-01` and agrees
- **THEN** the events before that day are gone, and so are the closed phases that are left empty

#### Scenario: Everything
- **WHEN** the user clears an ignored project and agrees
- **THEN** it has no phases and no events, and is still ignored

#### Scenario: Not agreed
- **WHEN** the user answers no
- **THEN** nothing is deleted
