# Spec Delta

## Purpose

Connects bash to griot with one snippet, which the user can read, or let griot add to a file of theirs.

## ADDED Requirements

### Requirement: The snippet
`griot init bash` SHALL print a snippet that records every command typed in the shells that load it, and SHALL change no file. The snippet SHALL work in bash 3.2 and later.

#### Scenario: Printed
- **WHEN** the user runs `griot init bash`
- **THEN** the snippet is printed, and no file changes

#### Scenario: Stock bash of macOS
- **WHEN** a shell of bash 3.2 loads the snippet and `false` is typed
- **THEN** `false` is recorded with exit code 1

#### Scenario: Griot removed
- **WHEN** a shell loads the snippet and `griot` is not installed
- **THEN** commands run as usual, and nothing is printed

### Requirement: Adding it to a file
`griot init bash --rc <file>` SHALL add the snippet to the end of the file, between two marker lines, and make the file when it is missing. It SHALL write through a symbolic link. When the markers are there already, it SHALL replace what is between them and nothing else.

#### Scenario: First time
- **WHEN** `~/.extra` has other lines and the user runs `griot init bash --rc ~/.extra`
- **THEN** the snippet is at the end, and the other lines are as they were

#### Scenario: Second time
- **WHEN** the user runs it again
- **THEN** the file is the same

#### Scenario: Symbolic link
- **WHEN** `~/.extra` is a link to a file in a dotfiles repository
- **THEN** that file has the snippet, and `~/.extra` is still a link
