---
name: cleanup
description: >
  Clean up GitHub resources created by the-power test environment framework.
  Delete repositories, teams, members, rulesets, webhooks, environments, and
  other resources. Suspend or unsuspend users on GHES.
keywords:
  - cleanup
  - delete
  - remove
  - destroy
  - teardown
  - suspend
  - unsuspend
---

# Cleanup

Remove resources created by the-power scripts. Each cleanup script sources
`.gh-api-examples.conf` for connection settings (`GITHUB_API_BASE_URL`,
`GITHUB_TOKEN`, `org`, `repo`) and uses `curl` to call the appropriate
GitHub REST API DELETE (or PUT) endpoint.

## Working directory

All cleanup scripts **must** be run from the root of a the-power repository
clone (the directory containing `.gh-api-examples.conf` and the
`delete-*.sh` scripts).

Find an existing clone:

```bash
find ~ -maxdepth 5 -name "delete-repo.sh" -path "*/the-power/*" 2>/dev/null
```

**Worktree warning:** If you are in a Copilot worktree, you may be in the
wrong project directory. Verify `.gh-api-examples.conf` exists and points at
the correct target instance before running any delete script.

## Safety warnings

- **Deletions are IRREVERSIBLE.** There is no undo.
- Always verify `.gh-api-examples.conf` points at the correct server before
  running any delete script.
- Review the target `org` and `repo` values in your config before deleting.
- GHES-only operations (suspend/unsuspend) will not work on github.com.
- Scripts that accept arguments will override config defaults - double-check
  what you pass on the command line.

## How the scripts work

1. Source `.gh-api-examples.conf` to load environment variables.
2. Accept optional positional arguments to override defaults (e.g. repo name,
   team slug, hook ID).
3. Call `curl -X DELETE` (or `curl -X PUT` for suspend) against the GitHub
   REST API using `${GITHUB_API_BASE_URL}` and `${GITHUB_TOKEN}`.

## Cleanup scripts by category

### Repositories

| Script | Description |
|--------|-------------|
| `delete-repo.sh [repo]` | Delete a repository from `${org}`. |
| `delete-a-file.sh` | Delete a single file from a repository. |

### Teams

| Script | Description |
|--------|-------------|
| `delete-team.sh <team_slug>` | Delete a single team from the organization. |
| `delete-many-teams.sh` | Delete all teams listed in `nato-alphabet.txt`. |
| `delete-team-member.sh` | Remove a member from a team. |
| `delete-teams-for-permissions.sh` | Delete teams created for permission testing. |
| `delete-admin-from-teams-for-permissions.sh` | Remove admin from permission-test teams. |
| `delete-an-enterprise-team.sh` | Delete an enterprise team. |

### Organization members

| Script | Description |
|--------|-------------|
| `delete-org-member.sh` | Remove a member from the organization. |

### Branch protection

| Script | Description |
|--------|-------------|
| `delete-branch-protection.sh` | Remove branch protection rules. |
| `delete-a-tag-protection-pattern-for-a-repository.sh` | Remove a tag protection pattern. |

### Rulesets

| Script | Description |
|--------|-------------|
| `delete-a-repository-ruleset.sh` | Delete a repository-level ruleset. |
| `delete-an-organization-repository-ruleset.sh` | Delete an organization-level ruleset. |
| `delete-an-enterprise-repository-ruleset.sh` | Delete an enterprise-level ruleset. |

### Webhooks

| Script | Description |
|--------|-------------|
| `delete-webhook.sh` | Delete a repository webhook. |
| `delete-a-repository-webhook.sh` | Delete a repository webhook (alternate). |
| `delete-an-organization-webhook.sh` | Delete an organization webhook. |

### Environments and deployments

| Script | Description |
|--------|-------------|
| `delete-environment.sh [env] [repo]` | Delete a deployment environment. |
| `delete-a-deployment.sh` | Delete a deployment. |

### References and branches

| Script | Description |
|--------|-------------|
| `delete-a-reference.sh` | Delete a git reference (branch or tag). |

### Secrets and variables

| Script | Description |
|--------|-------------|
| `delete-an-organization-secret.sh` | Delete an organization-level secret. |
| `delete-a-repository-variable.sh` | Delete a repository variable. |

### Code scanning and security

| Script | Description |
|--------|-------------|
| `delete-a-code-scanning-analysis-from-a-repository.sh` | Delete a code scanning analysis. |

### Keys and tokens

| Script | Description |
|--------|-------------|
| `delete-a-deploy-key.sh` | Delete a deploy key from a repository. |
| `delete-a-gpg-key-for-the-authenticated-user.sh` | Delete a GPG key. |
| `delete-a-public-key-for-the-authenticated-user.sh` | Delete a public SSH key. |
| `delete-public-key.sh` | Delete a public key. |
| `delete-an-app-authorization.sh` | Delete an app authorization. |
| `delete-an-app-token.sh` | Delete an app token. |
| `delete-impersonation-oauth-token.sh` | Delete an impersonation OAuth token. |

### Releases and assets

| Script | Description |
|--------|-------------|
| `delete-a-release-asset.sh` | Delete a release asset. |

### Pages

| Script | Description |
|--------|-------------|
| `delete-a-github-enterprise-cloud-pages-site.sh` | Delete a GitHub Pages site. |

### Milestones

| Script | Description |
|--------|-------------|
| `delete-a-milestone.sh` | Delete a milestone. |

### Codespaces

| Script | Description |
|--------|-------------|
| `delete-a-codespace-for-authenticated-user.sh` | Delete a codespace. |

### Audit log streaming

| Script | Description |
|--------|-------------|
| `delete-an-audit-log-streaming-configuration-for-an-enterprise.sh` | Delete an enterprise audit log stream. |

## GHES-specific: suspend and unsuspend users

These scripts only work on GitHub Enterprise Server. They call the
enterprise admin API and require site-admin privileges.

| Script | Description |
|--------|-------------|
| `suspend-a-user.sh [username]` | Suspend a user on GHES. Defaults to `${default_committer}`. |
| `unsuspend-a-user.sh [username]` | Unsuspend a user on GHES. Defaults to `${default_committer}`. |

## Examples

```bash
# Delete a specific repo
./delete-repo.sh my-test-repo

# Delete a team by slug
./delete-team.sh alpha

# Delete all nato-alphabet teams
./delete-many-teams.sh

# Delete an environment from a repo
./delete-environment.sh staging my-test-repo

# Suspend a user on GHES
./suspend-a-user.sh testuser

# Unsuspend a user on GHES
./unsuspend-a-user.sh testuser
```
