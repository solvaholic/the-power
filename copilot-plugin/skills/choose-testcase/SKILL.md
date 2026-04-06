---
name: choose-testcase
description: >
  Pick the right the-power testcase build script for a given goal.
  Covers testcase selection for GitHub API test environments including
  repos, pull requests, issues, GitHub Actions workflows, secret scanning,
  push protection, code scanning, CodeQL, rulesets, merge queues,
  self-hosted runners, environments, permissions, automerge,
  commit statuses, dependabot, GHES management, and enterprise features.
---

# Choose a Testcase

"the-power" ships a collection of `build-testcase*` scripts that each create a
different kind of GitHub API test environment. This skill helps you pick the
right one.

> **Note:** All build scripts must be run from the root of a the-power clone.
> If you are in a Copilot worktree or another project, `cd` to the directory
> containing `build-testcase` before running any script.

## Prerequisites

Every build script sources `.gh-api-examples.conf` at the repo root (either
directly or through the helper scripts it calls). Before running any testcase
you must:

1. Copy or create `.gh-api-examples.conf` in the repo root.
2. Set at minimum: `GITHUB_TOKEN`, `org`, `repo`, `hostname`, and
   `team_slug`. Some testcases need additional values (see notes below).
3. Have `jq`, `curl`, and `python3` available on your PATH.

## Decision Matrix

Use this table to find the script that matches your goal. Scripts are run from
the repo root, e.g. `./build-testcase` or `./build-testcase-workflow-simple`.

### Broad / Multi-Feature Environments

| Goal | Script | What it creates |
|------|--------|-----------------|
| Basic repo with PR, issue, branch protection, CODEOWNERS, release | `build-testcase` | Repo, webhook, README, workflow, CODEOWNERS, requirements.txt, branch, commits, issue, PR, branch protection, release, .gitattributes |
| Full enterprise environment (org, teams, users, repo, PR, branch protection) | `build-all.sh` | Organization, webhook, team, users, org members, repo with all the trimmings of build-testcase |
| Extended enterprise coverage (everything in build-all plus environments) | `build-all-megacoverage.sh` | Same as build-all.sh plus deployment environments |
| Quick timed verification of repo + security + PR lifecycle | `build-smoketest` | Timed run of repo creation, secret scanning, dependabot, code scanning, commits on default and feature branches, issue, PR, review comment, branch protection, approval, merge, release, and asset upload. Prints a summary table with durations and pass/fail |
| Dotcom-specific full setup (teams, projects, pages, gists, multi-repo) | `build-dotcom.sh` | Teams (closed, secret), org webhook, org project with columns, repo with branches/labels/PR/protection/release, pages, gist, public repo, private repo, internal repo |

### GitHub Actions Workflows

| Goal | Script | What it creates |
|------|--------|-----------------|
| Simple workflow with dispatch events | `build-testcase-workflow-simple` | Repo with a simple workflow file; prompts to trigger workflow or repository dispatch |
| Workflow with repository secrets | `build-testcase-workflow-secrets` | Repo with a workflow that accesses secrets, plus a syslog-to-csv script |
| Workflow with curl trace for debugging | `build-testcase-workflow-curl-trace` | Repo with a curl-trace workflow; prompts for dispatch |
| Experimental workflow (PR-triggered) | `build-testcase-workflow-experimental` | Repo, README, experimental workflow, branch, PR, branch protection |
| Workflow using a GitHub App | `build-testcase-workflow-github-app` | Repo, target repos, org-level secret for App private key, GitHub App workflow; prompts for dispatch |
| Workflow with simple self-hosted runner | `build-testcase-workflow-simple-self-hosted` | Repo with workflow, downloads and configures a self-hosted runner at repo level; prompts for dispatch |
| Maven build workflow | `build-testcase-workflow-maven` | Repo with Maven project and Maven CI workflow |
| Merge queue demo workflow | `build-testcase-workflow-merge-queue-demo` | Repo, webhook, workflow, branch ruleset with merge queue, branch, commits, issue, PR |
| General workflow (environments, deployments, notebooks) | `build-testcase-workflow` | Repo with environment, workflow, CODEOWNERS, RST and notebook files, deployment, branch, PR, branch protection |

### Security Features

| Goal | Script | What it creates |
|------|--------|-----------------|
| Secret scanning | `build-testcase-secret-scanning` | Repo with secret scanning enabled; clones locally so you can push test secrets with `test-commit-secret.sh` |
| Push protection | `build-testcase-push-protection` | Repo with push protection enabled; clones locally for `test-commit-secret.sh` |
| CodeQL zipslip vulnerability detection | `build-testcase-codeql-zipslip` | Repo with secret scanning, a JavaScript zipslip file, and a CodeQL workflow |
| Dependabot / vulnerable dependencies (shai-hulud) | `build-testcase-shai-hulud` | Repo with a vulnerable `package.json` (shai-hulud), simple workflow, CODEOWNERS, branch, PR, branch protection, release |

### Rulesets

| Goal | Script | What it creates |
|------|--------|-----------------|
| Ruleset with GitHub App override | `build-testcase-ruleset` | Repo with a branch-pattern ruleset that allows a GitHub App to bypass; tests commits via App and PAT |
| Ruleset with PR approval and org owner override | `build-testcase-ruleset-pr-approval` | Repo with ruleset (App + org-owner override), CODEOWNERS, branch, PR, approving review, App-driven merge |

### Self-Hosted Runners

| Goal | Script | What it creates |
|------|--------|-----------------|
| Repository-level self-hosted runner | `build-testcase-selfhosted-runner` | Downloads the Actions runner, registers it for the configured repo |
| Organization-level self-hosted runner | `build-testcase-selfhosted-runner-org` | Downloads the Actions runner, registers it for the configured org |
| Enterprise-level self-hosted runner | `build-testcase-selfhosted-runner-enterprise` | Downloads the Actions runner, registers it for the configured enterprise |

Runner testcases require `runner_version`, `runner_os`, `runner_platform`,
and the appropriate runner name (`repo_runner_name`, `org_runner_name`,
`ent_runner_name`) to be set in `.gh-api-examples.conf`.

### Pull Request Variations

| Goal | Script | What it creates |
|------|--------|-----------------|
| PR with commit statuses and checks | `build-testcase-with-commit-status` | Repo, branch, PR with optional and required commit statuses; interactive prompts to approve, update statuses, and create/update check runs |
| Automerge end-to-end | `build-testcase-automerge` | Repo, branch, PR with auto-merge enabled; waits for status checks to pass, then approves. Needs `pr_approver_token` |
| Force push scenario (branch rewritten after PR) | `build-testcase-with-force-push-danger` | Standard repo + PR, then force-updates the feature branch to its parent, destroying a commit |
| PR merge methods (merge, squash, rebase) | `build-testcase-show-pr-merge-methods` | Creates three repos (one per merge method), each with a full PR lifecycle that merges using that method |

### Permissions and Teams

| Goal | Script | What it creates |
|------|--------|-----------------|
| Repository permissions across teams | `build-testcase-permissions` | Repo with teams created per permission level, users assigned, an outside collaborator invited, plus standard PR lifecycle |

### Repository Variants

| Goal | Script | What it creates |
|------|--------|-----------------|
| Public, internal, and private repos | `build-testcase-repo-trifecta` | Creates three repos (public, internal, private), each with a full set of commits, branch, PR, branch protection, and release |
| Large binary file handling | `build-testcase-large-binary-jar` | Standard repo + PR + a large JAR file committed to the feature branch; clones and runs `git-sizer` |

### Environments and Deployments

| Goal | Script | What it creates |
|------|--------|-----------------|
| Environments with workflow | `build-testcase-environment` | Repo with an environment, workflow, CODEOWNERS, RST/notebook files, deployment, branch, PR, branch protection |

### GHES / Vulnerable Apps

| Goal | Script | What it creates |
|------|--------|-----------------|
| GHES Manage API v1 testcase | `build-testcase-ghe-manage-v1` | Exercises the GHES Manage v1 API endpoints: license, node metadata, SSH keys, settings, config-apply, maintenance mode, services status. GHES only |
| OWASP WebGoat (Java) | `build-testcase-goat` | Repo cloned locally; download WebGoat with `download-goat.sh` |
| OWASP WebGoat (.NET) | `build-testcase-goat-dotnet` | Repo cloned locally; download .NET WebGoat with `download-goat-dotnet.sh` |

## Combining Testcases

You can run multiple testcase scripts against the same `.gh-api-examples.conf`
to layer features. Common patterns:

- Run `build-all.sh` first to create the org/team/user structure, then run a
  focused testcase like `build-testcase-secret-scanning` for the repo.
- Change the `repo` value in `.gh-api-examples.conf` between runs to create
  multiple repos in the same org.
- Use `python3 gh-set-value.py --key repo --value my-new-repo` to change
  config values without hand-editing the file.

## GHES vs GitHub.com

Most testcases work on both GHES and GitHub.com (dotcom). Key differences:

- **GHES-only**: `build-testcase-ghe-manage-v1` requires the GHES Manage API
  and a `manage_ghes_password`.
- **Dotcom-only**: `build-dotcom.sh` uses features like Pages and Gists that
  may not be available or may differ on GHES.
- **Runner scripts**: When `hostname` is `api.github.com`, runner testcases
  automatically rewrite it to `github.com` for the runner config URL.
- **Internal repos**: The `internal` visibility option
  (`build-testcase-repo-trifecta`) requires an organization on GHES or
  GitHub Enterprise Cloud.
- **User creation**: Scripts like `pwr-create-users.sh` (used by `build-all.sh`)
  create users via the admin API, which is only available on GHES.

## Quick Reference

```
# Fastest path to a repo with a PR:
./build-testcase

# Full org + team + users + repo:
./build-all.sh

# Timed smoketest with pass/fail summary:
./build-smoketest

# Security testing:
./build-testcase-secret-scanning
./build-testcase-push-protection
./build-testcase-codeql-zipslip

# Actions workflows:
./build-testcase-workflow-simple
./build-testcase-workflow-secrets

# Rulesets:
./build-testcase-ruleset
./build-testcase-ruleset-pr-approval

# Self-hosted runners:
./build-testcase-selfhosted-runner          # repo level
./build-testcase-selfhosted-runner-org      # org level
./build-testcase-selfhosted-runner-enterprise  # enterprise level
```
