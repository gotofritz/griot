# Spec Delta

## Purpose

Tells which project and which tab a command belongs to, so that everything else can work with ids and know nothing about cmux.

## ADDED Requirements

### Requirement: Project and tab of a command
griot SHALL take the project from the cmux workspace and the tab from the cmux surface of the terminal it runs in. A project's id SHALL start with its source, as in `cmux:<workspace id>`.

#### Scenario: Terminal in cmux
- **WHEN** a command runs in a terminal with `CMUX_WORKSPACE_ID=W1` and `CMUX_SURFACE_ID=S1`
- **THEN** its project is `cmux:W1` and its tab is `S1`

#### Scenario: Terminal elsewhere
- **WHEN** `CMUX_WORKSPACE_ID` is not set or is empty
- **THEN** the command has no project

### Requirement: Name of a project
griot SHALL ask cmux for a project's name when it first sees the project, and SHALL store it. When cmux does not answer, the name SHALL be the id.

#### Scenario: First command of a project
- **WHEN** the first command of workspace `W1`, called `griot`, is recorded
- **THEN** the project is stored with the name `griot`

#### Scenario: Known project
- **WHEN** another command of that project is recorded
- **THEN** cmux is not asked again

#### Scenario: Cmux does not answer
- **WHEN** the first command of a project is recorded and `cmux` fails or is not installed
- **THEN** the command is stored, and the project's name is its id
