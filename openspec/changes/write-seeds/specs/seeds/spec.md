# Spec Delta

## Purpose

Turns a phase of work into a first text for a blog post, which the user edits and publishes themselves.

## ADDED Requirements

### Requirement: Making a seed
`griot seed` SHALL make a seed from the summaries and notes of a phase, the open one or `--phase`, store it and print it. `--angle` SHALL choose what kind of text it is: `journey`, which is the default, `tutorial` or `til`.

#### Scenario: Phase with summaries
- **WHEN** the open phase has five summaries and two notes
- **THEN** a seed made from all seven is printed and stored

#### Scenario: Again
- **WHEN** the user makes a second seed of the same phase
- **THEN** it is made from the summaries and notes, not from the first seed, and both are kept

#### Scenario: Nothing to use
- **WHEN** the phase has no summaries
- **THEN** it fails, says to run `griot summarize`, and calls no model

#### Scenario: Unknown angle
- **WHEN** the user runs `griot seed --angle poem`
- **THEN** it fails, and names the three there are

### Requirement: Exporting
`griot export --format md` SHALL print a project's summaries, notes and seeds as Markdown, by phase, of one phase with `--phase`. It SHALL call no model.

#### Scenario: Project
- **WHEN** a project has two phases
- **THEN** the text has a heading for each, with its summaries, notes and seeds under it
