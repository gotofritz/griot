# Spec Delta

## Purpose

Groups the commands of a phase into bursts, each one piece of work, so that a summary is about a goal and not about a command.

## ADDED Requirements

### Requirement: Bursts
griot SHALL start a new burst when nothing was typed for longer than the idle gap, 10 minutes unless `idle_minutes` says otherwise. It SHALL NOT start one because the tab changed.

#### Scenario: Pause
- **WHEN** five commands are typed in two minutes, and three more after 15 minutes
- **THEN** there are two bursts, of five and three commands

#### Scenario: Two tabs
- **WHEN** commands alternate between two tabs with no pause
- **THEN** they are one burst

#### Scenario: Long command
- **WHEN** a build runs for 20 minutes and the next command follows one minute after it ends
- **THEN** they are one burst

### Requirement: Noise
griot SHALL leave out of a burst the commands that say nothing about its goal: `clear`, `pwd`, `exit`, `history`, and `ls` and `cd` without a path. It SHALL count a command repeated in a row once. A burst with nothing left SHALL NOT be summarised.

#### Scenario: Path kept
- **WHEN** a burst has `ls` and `ls -la ~/.config/opencode/`
- **THEN** only the second is kept

#### Scenario: Repeats
- **WHEN** `cargo test` is typed four times in a row
- **THEN** it is kept once, with the number of times

#### Scenario: Only noise
- **WHEN** a burst is `ls`, `clear` and `pwd`
- **THEN** it gets no summary, and is not looked at again
