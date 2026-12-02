# One block per repository. Another repository is another module block, and
# an import block per resource it already has (imports.tf), the first time.

module "griot" {
  source = "./modules/repository"

  name        = "griot"
  description = "A prototype that records what you do in your terminal and turns it into stories. Built for cmux."
  visibility  = "public"

  # As the repository has them today. Neither is used; turn them off when you
  # want the plan to show it.
  has_wiki     = true
  has_projects = true

  # The checks a pull request into main waits for: .github/workflows/. There
  # is no workflow yet; add its job names here when one exists, or a pull
  # request will wait for a check that never reports.
  required_checks = []
}
