# Tasks

## 1. Bursts (#7)

- [ ] 1.1 Split on the idle gap, counted from the end of a command
- [ ] 1.2 Leave out noise and repeats
- [ ] 1.3 Try it on a day or two of real commands with `griot events`, and correct the gap and the noise in the spec

## 2. Models (#8)

- [ ] 2.1 The `Summarizer` trait with a fake, and the prompt with its version
- [ ] 2.2 The configuration file, with a model for each project
- [ ] 2.3 Reading the answer, and asking once more
- [ ] 2.4 Anthropic, against a local HTTP server in the tests
- [ ] 2.5 Ollama, the same way

## 3. Commands (#9)

- [ ] 3.1 The migration for `summaries`, `events.summary_id` and `calls`
- [ ] 3.2 `griot summarize`, with `--project` and `--since`, and the limit on calls
- [ ] 3.3 `--redo`
- [ ] 3.4 `griot list` and `griot show`

## 4. Finish

- [ ] 4.1 Update `README.md` and `AGENTS.md`
- [ ] 4.2 Run `make qa`
