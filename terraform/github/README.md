# GitHub settings

The repository's settings on GitHub, kept as Terraform so that another
repository can be set up the same way. Each repository is one `module` block in
`main.tf`. The house rules are in `modules/repository/`: squash merges only, a
default branch that changes only through a pull request whose checks pass, and
no `claude/…` branches. A Claude Code cloud session is told to push to
`claude/<something>`. The `blocked branches` ruleset refuses both creating such
a branch and pushing to one. Deleting one is still allowed, so old ones can be
cleared up. `AGENTS.md` names branches `[<issue>-]<type>-<slug>` instead, and
`.claude/hooks/check-branch-name.sh` enforces the same rule locally.

Copied from `nutrisho-django-prototype`, which keeps the same module.

## Apply

CI applies it: a pull request that changes `terraform/` gets a plan in its run
summary, and the merge to `main` applies it (`.github/workflows/terraform.yml`).
Nothing applies it from a laptop by default.

### One-time setup

1. **HCP Terraform.** Create an organization and a workspace (CLI-driven) and set
   its execution mode to **Local**: HCP then only stores the state.
2. **Repository variables** (Settings, Secrets and variables, Actions):
   `TF_CLOUD_ORGANIZATION` and `TF_WORKSPACE`.
3. **Repository secrets:** `TF_API_TOKEN` (an HCP Terraform token) and
   `TF_GITHUB_TOKEN`, a fine-grained token for this repository with
   *Administration: read and write*. The built-in `GITHUB_TOKEN` cannot change
   settings or rulesets. The token expires: put the date in a reminder.
4. Open a pull request that touches `terraform/`; its plan is the first check
   that the setup works. The merge applies it.

To plan or apply by hand, with the same state:

```bash
cd terraform/github
export GITHUB_TOKEN=$(gh auth token) TF_CLOUD_ORGANIZATION=<org> TF_WORKSPACE=<workspace>
terraform login
terraform init
terraform plan
```

The first plan imports what the repository already has (`imports.tf`) and
creates two rulesets, `main` and `blocked branches`. Besides those, it changes
the merge settings: the repository allows merge commits and rebase merges today,
and the module allows squash merges only; it also turns on auto-merge, update
branch and deleting branches once merged. Any other change is a setting that
differs from what is written here: correct the Terraform, not the repository,
unless the change is wanted.

Turning on `main`'s ruleset means nothing, not even the owner, pushes to `main`
directly afterwards: every change goes through a pull request. That is the
point, but do it knowingly.

The state is in HCP Terraform, never in git. Do not apply from two places at
once; the workflow serialises its own runs only.

## What it does not cover yet

Terraform leaves these as they are:

- Actions: allowed actions, workflow permissions, secrets and variables
- Dependabot: alerts, security updates and secrets
- code security and analysis (secret scanning, push protection)
- environments, webhooks, deploy keys, collaborators, Pages and autolinks
- labels (`main.tf` sets none)

## Before the first apply

These have not been through `terraform validate` yet; Terraform was not
available where this was written:

- `allowed_merge_methods` on the ruleset needs a recent 6.x provider. If
  `validate` refuses it, update the provider rather than dropping it: without
  it, an apply would allow every merge method on `main` again.
- The `main` ruleset also has *Require approval for unattributed changes* on in
  `nutrisho-django-prototype`. The provider has no field for it, so check
  the setting on this repository after the first apply.
- `has_downloads` is deprecated in the provider, and gives a warning.
- `required_checks` is empty until a workflow exists. Add the job names then.

## Another repository

Add a `module` block to `main.tf` with its name and its checks. If it already
exists, add an import block for each resource it already has, as `imports.tf`
does for this one. A new repository needs no imports.
