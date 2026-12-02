#!/usr/bin/env bash
# Block writing a Rust source module that has no test.
#
# Adapted from nutrisho-django-prototype's check-tdd.sh, which looks for a
# sibling foo.test.ts. Rust keeps unit tests in the same file, so a module
# `crates/<crate>/src/foo.rs` is satisfied by any of:
#
#   - a `#[cfg(test)]` block already in the file, or in the content being
#     written or the text being inserted by this very edit;
#   - an integration test in `crates/<crate>/tests/`: `foo.rs`, `foo_*.rs`,
#     or a `foo/` directory.
#
# The same rule covers a plain `src/` at the repository root.
#
# This is a guard rail, not a proof of test-first: it cannot see the order
# you wrote things in. The tdd skill carries the actual discipline.
#
# Exempt: main.rs, lib.rs, mod.rs, build.rs (wiring, not behaviour), anything
# under tests/, benches/, examples/ or target/, and non-Rust files.
#
# Escape hatch: SKIP_TDD_HOOK=1, only for generated code or config, and only
# after asking (AGENTS.md).
set -uo pipefail

[[ "${SKIP_TDD_HOOK:-}" == "1" ]] && exit 0

INPUT=$(cat)
FILE=$(jq -r '.tool_input.file_path // empty' <<<"$INPUT" 2>/dev/null)
[[ -n "$FILE" ]] || exit 0
# Write sends `content`; Edit sends `new_string`. Either may add the tests.
INCOMING=$(jq -r '.tool_input.content // .tool_input.new_string // empty' <<<"$INPUT" 2>/dev/null)

ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
REL="${FILE#"$ROOT"/}"

# --- only Rust source under a src/ directory is gated -----------------------
[[ "$REL" == *.rs ]] || exit 0
case "/$REL" in
  */src/*) ;;
  *) exit 0 ;;
esac

BASE=$(basename "$REL")
STEM="${BASE%.rs}"

# --- wiring and non-source trees --------------------------------------------
case "$BASE" in
  main.rs | lib.rs | mod.rs | build.rs) exit 0 ;;
esac
case "/$REL/" in
  */tests/* | */benches/* | */examples/* | */target/* | */.claude/*) exit 0 ;;
esac

# --- the crate directory: everything before the last `src/` -----------------
CRATE_DIR="${REL%%/src/*}"
if [[ "$REL" == src/* ]]; then
  CRATE_DIR="."
fi

# --- is there a test? --------------------------------------------------------
if grep -q '#\[cfg(test)\]' <<<"$INCOMING"; then exit 0; fi
if [[ -f "$ROOT/$REL" ]] && grep -q '#\[cfg(test)\]' "$ROOT/$REL"; then exit 0; fi

TESTS="$ROOT/$CRATE_DIR/tests"
if [[ -d "$TESTS" ]]; then
  [[ -f "$TESTS/$STEM.rs" ]] && exit 0
  [[ -d "$TESTS/$STEM" ]] && exit 0
  compgen -G "$TESTS/${STEM}_*.rs" >/dev/null && exit 0
fi

# --- block -------------------------------------------------------------------
jq -nc --arg stem "$STEM" --arg rel "$REL" \
  '{continue:false,
    stopReason:("TDD violation: no test covers \($rel). Write a failing test FIRST: a #[cfg(test)] mod tests in the file, or tests/\($stem).rs for the crate. Watch it fail, then implement.")}'
exit 0
