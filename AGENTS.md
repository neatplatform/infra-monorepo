# AGENTS.md

Guidance for AI coding agents working in this repository.

## Purpose

`infra-monorepo` is the single source of truth for NeatPlatform's infrastructure as code (IaC).
Everything is managed with [Terraform](https://terraform.io), with state stored remotely in HCP Terraform (Terraform Cloud).

## Structure

```
modules/<provider>/<module>/    Reusable child modules (no backend, no provider config)
projects/<provider>/            Root modules — one per provider
project.mk                      Shared Make targets for every root project
module.mk                       Shared Make targets for every module
.github/workflows/              CI: Terraform validation
.claude/settings.json           Enables the neatplatform/skills plugins (dev, infra)
```

## Conventions

  - **File Layout**
    - Every module/project uses `main.tf`, `variables.tf`, `outputs.tf`, `locals.tf`, `versions.tf`.
    - Root projects additionally split resources into concern-specific files.
  - **Version Constraints**
    - Reusable modules set only their minimum allowed versions of Terraform and providers (`>= X.Y.Z`).
    - Root projects set both a lower and an upper bound for Terraform and each provider (`~> X.Y`).
    - Commit `.terraform.lock.hcl` for root projects only.
  - **Comments**
    - Precede each block with a link to its Terraform/provider documentation, matching existing files.
  - **Variables**
    - Always set `description` and `type`; set `nullable` explicitly; mark secrets `sensitive = true`.
    - Add `validation` blocks for constrained values.
  - **Module Sources**
    - Root projects reference local modules by relative path (`../../modules/...`).
  - **Secrets**
    - Never commit `*.tfvars`, `*.tfbackend`, or state files (all gitignored).
    - Locally, provider tokens go in `terraform.tfvars`, and the HCP Terraform token in `remote.tfbackend`.
    - Remote runs in HCP Terraform read tokens from the workspace's variables.
    - CI only validates with `-backend=false`, so it needs no tokens.
  - **Docs**
    - After changing a module's variables or outputs, regenerate its README with `make docs`.
  - **Makefiles**
    - Shared targets live in the root `project.mk` and `module.mk`.
    - Each directory's `Makefile` starts with `include` of the matching file via a relative path
      and only adds what is specific to that project or module. Do not copy shared targets into it.
      - Customize a shared target by adding a project-prefixed hook target as a prerequisite
        instead of overriding its recipe, e.g. `terraform.tfvars: github-tfvars` in `projects/github/Makefile`.
      - Document every user-facing target with a trailing `## description` and group targets under `#### Section` headers,
        so they show up in `make help`, the default goal.
      - Add a target to the shared `.mk` file only when it applies to every project or module.

### GitHub

  - **Repositories** — add new GitHub repos as a `module "<repo-name>"` block in `projects/github/repositories.tf`.
    Enable `merge_queue = {}` and list `required_checks` (GitHub Actions `integration_id = 15368`) where CI exists.

## Workflows

### GitHub

```bash
cd projects/github
make                                    # list available targets (same as make help)
make terraform.tfvars remote.tfbackend  # create local credential files, then fill them in
make init                               # terraform init with the remote backend
terraform fmt -recursive
terraform validate
terraform plan
```

  - Agents should run `terraform fmt` and `terraform validate`.
    Use `terraform init -backend=false` if no credentials are available.
    Do **not** run `terraform apply` or `terraform import` unless explicitly asked.
  - Existing resources must be imported before management — see `projects/github/README.md`.

## Adding a New Project

  1. **Code**: for a new provider or platform, create `projects/<provider>/` with the standard files,
     using `projects/github` as the template. `main.tf` holds the remote backend and provider config.
  2. **Makefile**: include `../../project.mk` and hook in the project's `terraform.tfvars` contents.
  3. **State**: create a matching HCP Terraform workspace with its working directory set to the project path.
  4. **CI**: in `.github/workflows/terraform.yml`, add a `check-paths` step for the project and a validation job gated on it.
  5. **Docs**: add a `README.md` for the project, and document any new tokens and required scopes in the root `README.md`.

## Adding a New Module

  1. **Code**: for a reusable building block shared by projects, create `modules/<provider>/<module>/` with the standard files,
     using `modules/github/repository` as the template. No backend or provider config, and no lock file.
  2. **Makefile**: include `../../../module.mk`, which provides `make docs`.
  3. **Docs**: run `make docs` to generate the module's `README.md`.
  4. **CI**: add the module's path to the `check-paths` filter of each project that uses it,
     so module changes trigger that project's validation.

## Future Direction

  - Expand GitHub management: teams and memberships (`teams.tf`),
    organization rulesets and webhooks (`organization.tf`), and per-repo secrets and labels.
  - Add projects for cloud providers, DNS, and other SaaS platforms as the organization grows.
  - Extend CI beyond `validate` — e.g. `fmt -check`, linting (tflint), security scanning, and speculative plans.
  - Move authentication from personal access tokens toward GitHub Apps and short-lived credentials.

## Agent Tooling

The `dev` and `infra` plugins from `neatplatform/skills` provide skills for this repo,
such as updating Terraform/provider versions and GitHub Actions versions. Prefer them for those tasks.
