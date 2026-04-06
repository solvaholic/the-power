---
name: scale-environment
description: >
  Scale up a test environment by bulk-creating repos, users, orgs, teams,
  issues, branches, PRs, and commits using the-power's create-many scripts.
keywords:
  - scale
  - bulk
  - many
  - create-many
  - performance
  - repos
  - users
  - orgs
  - teams
---

# Scale Environment

Bulk-create GitHub resources to populate a test environment. Three performance
tiers are available depending on how fast you need to go.

## Working directory

All scaling scripts **must** be run from the root of a the-power repository
clone (the directory containing `.gh-api-examples.conf` and the
`create-many-*.sh` scripts).

Find an existing clone:

```bash
find ~ -maxdepth 5 -name "create-many-repos.sh" -path "*/the-power/*" 2>/dev/null
```

**Worktree warning:** If you are in a Copilot worktree, verify you are in
the correct directory before bulk-creating resources. Check that
`.gh-api-examples.conf` exists and points at the intended target instance.

## Safety first

Start small. Create 10-50 resources to verify your config before scaling to
hundreds or thousands. Bulk creation is not easily reversible.

**Creating users is GHES-only.** The `create-many-users.sh` and
`python-create-many-users-*` scripts call the site admin API, which is only
available on GitHub Enterprise Server - not github.com.

## Configuration

All bulk scripts read defaults from `.gh-api-examples.conf`. Set these
variables before running:

```
number_of_repos=3
number_of_orgs=3
number_of_teams=3
number_of_branches=10
number_of_users_to_create_on_ghes=3

repo_prefix="gestrepo"
org_prefix="fruitbat"
user_prefix="testusertoad"
team_prefix="testteam"
branch_prefix="testbranch"
file_prefix="testfile"
```

The Python scripts also accept CLI overrides:

```
python3 python-create-many-repos-connection-reuse.py --repos 1000 --prefix mtst1 --org acme
```

## Performance tiers

### Tier 1 - Shell scripts (simplest)

Plain curl-in-a-loop. Easy to read and modify. Each request opens a new
connection.

| Script | What it creates |
|--------|----------------|
| `create-many-repos.sh` | Repositories in an org |
| `create-many-users.sh` | Users (GHES only) |
| `create-many-teams.sh` | Teams in an org |
| `create-many-organizations.sh` | Organizations |
| `create-many-issues.sh` | Issues on a repo |
| `create-many-branches.sh` | Branches via the API |
| `create-many-branches-in-checked-out-repo.sh` | Branches via local git |
| `create-many-pull-requests.sh` | Pull requests |
| `create-many-commits-in-checked-out-repo.sh` | Commits via local git |
| `create-many-project-cards.sh` | Project cards |
| `create-many-repos-in-org-n.sh` | Repos across numbered orgs |
| `create-many-orgs-with-many-repos-and-inflate-them-with-goodies.sh` | Orgs + repos + extras |

### Tier 2 - Python with connection reuse (roughly 2x faster)

Reuses a single `http.client.HTTPSConnection` for all requests, cutting out
TCP/TLS handshake overhead per call.

| Script | What it creates |
|--------|----------------|
| `python-create-many-repos-connection-reuse.py` | Repositories |
| `python-create-many-orgs-connection-reuse.py` | Organizations |
| `python-create-many-users-connection-reuse.py` | Users (GHES only) |
| `python-create-many-issues-connection-reuse.py` | Issues |
| `python-create-many-issues-w-comments-connection-reuse.py` | Issues with comments |

### Tier 3 - Python with connection pooling (roughly 4x faster)

Uses `urllib3` connection pooling for maximum throughput. Requires an extra
dependency:

```
pip install urllib3
```

| Script | What it creates |
|--------|----------------|
| `python-create-many-repos-connection-reuse-pool.py` | Repositories |
| `python-create-many-orgs-connection-reuse-pool.py` | Organizations |
| `python-create-many-users-connection-reuse-pool.py` | Users (GHES only) |

## Benchmarks

All benchmarks measured against a GHES test instance.

### 30 repos

| Method | Time |
|--------|------|
| `create-many-repos.sh` | ~32s |
| `python-create-many-repos-connection-reuse.py` | ~16s |

### 1000 repos

| Method | Time |
|--------|------|
| `create-many-repos.sh` | ~15 min |
| `python-create-many-repos-connection-reuse.py` | ~9 min |
| `python-create-many-repos-connection-reuse-pool.py` | ~3 min |

### 1000 orgs

| Method | Time |
|--------|------|
| `python-create-many-orgs-connection-reuse.py` | ~7 min |

## Choosing a tier

- **Just need a handful of resources?** Tier 1 shell scripts are fine.
- **Need hundreds?** Tier 2 connection reuse saves real time.
- **Need 1000+?** Tier 3 pooling is the way to go. Install urllib3 first.

## Example workflow

```bash
# 1. Configure
vim .gh-api-examples.conf   # set number_of_repos=50, org, token, etc.

# 2. Verify with a small run
number_of_repos=5 ./create-many-repos.sh

# 3. Scale up with Python pooling
pip install urllib3
python3 python-create-many-repos-connection-reuse-pool.py --repos 1000 --prefix load --org acme
```
