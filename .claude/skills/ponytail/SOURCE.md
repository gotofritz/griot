# Source

Upstream: https://github.com/DietrichGebert/ponytail, MIT (`LICENSE` beside this
file), at commit `ebd8654c2c627f721eb8f9c0d1bd4090a29f9e10` (2026-11-22).

## Copied unchanged

- `skills/ponytail/SKILL.md` → `.claude/skills/ponytail/SKILL.md`
- `skills/ponytail-review/SKILL.md`, `skills/ponytail-audit/SKILL.md` and
  `skills/ponytail-debt/SKILL.md` → `.claude/skills/ponytail-*/SKILL.md`

To update one, copy the file again and change the commit here; do not edit a
copied `SKILL.md` in place.

## Ported, not copied

The activation is upstream's `hooks/ponytail-{config,activate,mode-tracker,
statusline}` rewritten in bash, in the shape of this repository's caveman hooks,
so it needs no Node and runs on bash 3.2: `.claude/hooks/ponytail-*.sh`, with
tests in `.claude/hooks/test-ponytail.sh`. Behaviour that follows upstream:
levels `lite`, `full` and `ultra`; `/ponytail [level]`; deactivation only as the
whole message; the default from the environment, then the config file, then
`full`.

Where it differs, on purpose:

- A fresh session starts at the default level; only a resume or a compaction
  keeps the level you switched to. (Upstream re-injects on every start.)
- The per-turn reminder is one line, not the whole ruleset, and says that the
  failing test still comes first.
- No `/ponytail default <level>` command, and no `band`.

## Not copied

- `ponytail-gain` — a scoreboard of upstream's own benchmark figures, whose
  source file is not in this repository.
- `ponytail-help` — describes the plugin installer and the band.
- The "task board" (`hooks/band/`, the ledger and its optional webhook): it
  writes per-turn cost and task names to disk and can send them to a URL.
- The adapters for other agents (Cursor, Codex, Copilot, OpenCode and the
  rest), the benchmarks and the examples.
