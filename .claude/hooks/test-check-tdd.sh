#!/usr/bin/env bash
# Tests for check-tdd.sh. Run: bash .claude/hooks/test-check-tdd.sh (or make test-hooks)
set -uo pipefail

HOOK="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-tdd.sh"
PASS=0
FAIL=0

# run <expect: allow|block> <description> <tool: Write|Edit> <file_path> <incoming text> [files to pre-create as path=content...]
run() {
  local expect="$1" desc="$2" tool="$3" file="$4" incoming="$5"
  shift 5

  local sandbox
  sandbox=$(mktemp -d)
  (cd "$sandbox" && git init -q .)

  local spec path body
  for spec in "$@"; do
    path="${spec%%=*}"
    body="${spec#*=}"
    mkdir -p "$sandbox/$(dirname "$path")"
    printf '%s\n' "$body" >"$sandbox/$path"
  done
  mkdir -p "$sandbox/$(dirname "$file")"

  local payload out actual
  if [[ "$tool" == Write ]]; then
    payload=$(jq -nc --arg f "$sandbox/$file" --arg c "$incoming" \
      '{tool_name:"Write",tool_input:{file_path:$f,content:$c}}')
  else
    payload=$(jq -nc --arg f "$sandbox/$file" --arg c "$incoming" \
      '{tool_name:"Edit",tool_input:{file_path:$f,old_string:"x",new_string:$c}}')
  fi
  out=$(cd "$sandbox" && bash "$HOOK" <<<"$payload" 2>/dev/null)

  if [[ -z "$out" ]]; then
    actual=allow
  elif grep -q '"continue":false' <<<"$out"; then
    actual=block
  else
    actual=allow
  fi

  if [[ "$actual" == "$expect" ]]; then
    PASS=$((PASS + 1))
    printf '  ok   %s\n' "$desc"
  else
    FAIL=$((FAIL + 1))
    printf '  FAIL %s (expected %s, got %s)\n' "$desc" "$expect" "$actual"
    [[ -n "$out" ]] && printf '       output: %s\n' "$out"
  fi

  rm -rf "$sandbox"
}

TESTMOD='#[cfg(test)]
mod tests { #[test] fn it_works() {} }'

echo "check-tdd.sh"

# --- gated source without a test --------------------------------------------
run block "new module, no test"            Write crates/core/src/redact.rs 'pub fn redact() {}'
run block "edit of a module with no test"  Edit  crates/core/src/redact.rs 'fn more() {}' 'crates/core/src/redact.rs=pub fn redact() {}'
run block "plain src/ at the root"         Write src/redact.rs 'pub fn redact() {}'
run block "nested module, no test"         Write crates/core/src/db/pool.rs 'pub fn pool() {}'
run block "tests dir for another stem"     Write crates/core/src/redact.rs 'pub fn redact() {}' 'crates/core/tests/segment.rs=#[test] fn t() {}'

# --- a test in the file ------------------------------------------------------
run allow "new module with inline tests"       Write crates/core/src/redact.rs "pub fn redact() {}
$TESTMOD"
run allow "edit adds the test module"          Edit  crates/core/src/redact.rs "$TESTMOD" 'crates/core/src/redact.rs=pub fn redact() {}'
run allow "edit of a file that has tests"      Edit  crates/core/src/redact.rs 'fn more() {}' "crates/core/src/redact.rs=pub fn redact() {}
$TESTMOD"
run allow "root src/ with inline tests"        Write src/redact.rs "pub fn redact() {}
$TESTMOD"

# --- an integration test -----------------------------------------------------
run allow "tests/<stem>.rs"          Write crates/core/src/redact.rs 'pub fn redact() {}' 'crates/core/tests/redact.rs=#[test] fn t() {}'
run allow "tests/<stem>_*.rs"        Write crates/core/src/redact.rs 'pub fn redact() {}' 'crates/core/tests/redact_secrets.rs=#[test] fn t() {}'
run allow "tests/<stem>/ directory"  Write crates/core/src/redact.rs 'pub fn redact() {}' 'crates/core/tests/redact/main.rs=#[test] fn t() {}'
# a test in another crate must not count
run block "another crate's tests"    Write crates/core/src/redact.rs 'pub fn redact() {}' 'crates/cli/tests/redact.rs=#[test] fn t() {}'

# --- exempt by kind ----------------------------------------------------------
run allow "main.rs"        Write crates/cli/src/main.rs 'fn main() {}'
run allow "lib.rs"         Write crates/core/src/lib.rs 'pub mod redact;'
run allow "mod.rs"         Write crates/core/src/db/mod.rs 'pub mod pool;'
run allow "build.rs"       Write crates/core/build.rs 'fn main() {}'
run allow "integration test itself" Write crates/core/tests/redact.rs '#[test] fn t() {}'
run allow "bench"          Write crates/core/benches/redact.rs 'fn main() {}'
run allow "example"        Write crates/core/examples/demo.rs 'fn main() {}'

# --- not gated at all --------------------------------------------------------
run allow "markdown"       Write docs/plans/001.md '# plan'
run allow "Cargo.toml"     Write crates/core/Cargo.toml '[package]'
run allow "shell script"   Write shell/griot.bash 'echo hi'
run allow "hook script"    Write .claude/hooks/check-tdd.sh '#!/bin/bash'
run allow ".rs outside src/" Write scripts/gen.rs 'fn main() {}'

# --- escape hatch ------------------------------------------------------------
sandbox=$(mktemp -d)
(cd "$sandbox" && git init -q . && mkdir -p crates/core/src)
payload=$(jq -nc --arg f "$sandbox/crates/core/src/x.rs" '{tool_input:{file_path:$f,content:"fn x(){}"}}')
out=$(cd "$sandbox" && SKIP_TDD_HOOK=1 bash "$HOOK" <<<"$payload" 2>/dev/null)
if [[ -z "$out" ]]; then
  PASS=$((PASS + 1))
  echo "  ok   SKIP_TDD_HOOK=1 bypasses"
else
  FAIL=$((FAIL + 1))
  echo "  FAIL SKIP_TDD_HOOK=1 bypasses"
fi
rm -rf "$sandbox"

echo
printf 'passed %d, failed %d\n' "$PASS" "$FAIL"
[[ "$FAIL" -eq 0 ]]
