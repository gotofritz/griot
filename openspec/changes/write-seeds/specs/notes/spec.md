# Spec Delta

## Purpose

Keeps the reasons that commands cannot show, in the user's own words, next to the work they explain.

## ADDED Requirements

### Requirement: Adding a note
`griot note "<text>"` SHALL store the text, redacted, as a note in the open phase of the project, with its time.

#### Scenario: Note
- **WHEN** the user runs `griot note "chose SQLite because nothing has to run"`
- **THEN** `griot events` shows it among the commands, marked as a note

#### Scenario: Ignored project
- **WHEN** the project is ignored
- **THEN** the command fails, says why, and stores nothing

### Requirement: Notes in a summary
griot SHALL give the model the notes that fall within a burst, apart from the commands, as the user's own reasons. A note SHALL NOT start or end a burst.

#### Scenario: Note in a burst
- **WHEN** a note is added between two commands of a burst
- **THEN** the request for that burst has the note, marked as the user's
