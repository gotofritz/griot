# Tasks

## 1. Before any code (#2)

- [ ] 1.1 In a cmux tab with stock bash, check that `CMUX_WORKSPACE_ID` and `CMUX_SURFACE_ID` are set, that the workspace id is one that `cmux list-workspaces --json` returns, and the field names of that command. Needs the user's Mac
- [ ] 1.2 Write what was found in `design.md`, and correct the specs if it differs

## 2. Workspace and storage (#3)

- [ ] 2.1 Make the Cargo workspace with `griot-core` and `griot-cli`, so that `make qa` passes
- [ ] 2.2 Add the migrations, with a test that running them twice changes nothing
- [ ] 2.3 Open the database with WAL, a busy timeout and foreign keys, at the default path or `$GRIOT_DB`

## 3. Redaction (#4)

- [ ] 3.1 Named secrets: assignments, flags, headers
- [ ] 3.2 Secrets known by their form, and paths that must stay
- [ ] 3.3 Redacting again

## 4. Recording (#5)

- [ ] 4.1 `identity::resolve`, and the names of projects, with a fake `cmux`
- [ ] 4.2 `griot record`: what is stored, what is left out, ignored projects, phases opened by the first event
- [ ] 4.3 Silence: every error, and wrong arguments
- [ ] 4.4 Vendor bash-preexec, and write the snippet and `griot init bash`, with a test that runs it in the bash of the machine, and a check by hand in macOS's 3.2
- [ ] 4.5 `griot init bash --rc`
- [ ] 4.6 Measure what `record` adds to a command, and put the number in the pull request

## 5. Projects and phases (#6)

- [ ] 5.1 Naming a project, `griot project list`, `ignore` and `unignore`
- [ ] 5.2 `griot phase new` and `list`
- [ ] 5.3 `griot events`
- [ ] 5.4 `griot clear`

## 6. Finish

- [ ] 6.1 Run `make qa` in CI (#13)
- [ ] 6.2 Update `README.md` and `AGENTS.md`
- [ ] 6.3 Run `make qa`

## Workflow follow-up

- Use it for a day or two before `summarize-phases`, so that the bursts are tuned on real commands
