# What the repository already has, adopted into the state on the first
# `terraform apply`, so that plan shows changes rather than creations. Once
# applied, these blocks do nothing and can stay or go.
#
# The `main` and `blocked branches` rulesets have no import: the repository
# had no ruleset when this was written, so both are created.

import {
  to = module.griot.github_repository.this
  id = "griot"
}

import {
  to = module.griot.github_branch_default.this
  id = "griot"
}
