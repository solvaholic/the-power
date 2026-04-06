---
name: run-testcase
description: "Execute testcases in the-power framework and interpret their HTTP output, status codes, and error patterns."
keywords:
  - run
  - execute
  - testcase
  - output
  - HTTP
  - status
  - error
  - debug
---

# Run Testcase

Run testcases from the-power and interpret their output. Testcases create GitHub resources (repos, branches, issues, pull requests, workflows) via the GitHub API using curl.

## Working directory

All scripts **must** be run from the root of a the-power repository clone
(the directory containing `build-testcase`, `configure.py`, and
`.gh-api-examples.conf`).

Find an existing clone:

```bash
find ~ -maxdepth 5 -name "build-testcase" -path "*/the-power/*" 2>/dev/null
```

**Worktree warning:** If you are in a Copilot worktree
(`~/.copilot/copilot-worktrees/` or `~/.copilot/worktrees/`), you may be in
the wrong project. Verify the current directory has the build scripts before
running anything.

## Prerequisites

1. **`.gh-api-examples.conf` must exist** in the working directory. Generate it with:

   ```bash
   python3 configure.py
   ```

   This file provides `GITHUB_TOKEN`, `GITHUB_API_BASE_URL`, and other variables sourced by every script.

2. **Required tools:**
   - `jq` - used to build JSON payloads and parse API responses
   - `curl` - performs all HTTP calls to the GitHub API
   - `python3` - needed by some scripts (e.g. `configure.py`, JSON file generators)
   - `bash` 5.x - a few scripts use `declare -A` (Mac ships 3.2; install via `brew install bash`)

3. **A valid Personal Access Token (PAT)** configured in `.gh-api-examples.conf`.

## Before you run

Most `build-testcase*` scripts assume the target **org already exists**.
Before running a testcase, verify the org is accessible:

```bash
./get-an-organization.sh
```

If it returns 404, either:

- **Create the org first** (GHES only - requires site-admin token):
  ```bash
  curl -sk -X POST \
    -H "Authorization: token ${GITHUB_TOKEN}" \
    -H "Content-Type: application/json" \
    "${GITHUB_API_BASE_URL}/admin/organizations" \
    -d "{\"login\":\"${org}\",\"admin\":\"$(./get-authenticated-user.sh | jq -r .login)\"}"
  ```
- **Use `build-all.sh`** instead - it creates the org, team, and users
  before building the testcase.

## How to Run

### Full testcases (build-testcase scripts)

Each `build-testcase*` script orchestrates multiple API calls to set up a complete scenario:

```bash
./build-testcase              # Default testcase: repo, webhook, commits, branch, issue, PR, release
./build-testcase-workflow-simple   # Repo with a simple GitHub Actions workflow
./build-testcase-secret-scanning   # Repo configured for secret scanning
./build-testcase-ruleset           # Repo with repository rulesets
```

These scripts print highlighted status lines and pipe each API response through `jq` to extract key fields (names, URLs, IDs).

### Individual scripts (standalone)

Any script can be run on its own after `.gh-api-examples.conf` is sourced:

```bash
./create-repo.sh              # Create a repository
./create-branch.sh            # Create a branch
./create-commit-readme.sh     # Commit a README file
./create-pull-request.sh      # Open a pull request
./create-an-issue.sh          # Create an issue
./set-branch-protection.sh    # Set branch protection rules
```

Most scripts accept an optional positional argument to override the default resource name (e.g. `./create-repo.sh my-repo`).

## Understanding Output

Every script sources `.gh-api-examples.conf` then calls curl with bearer-token auth. The raw API JSON response is printed to stdout.

### Success indicators

- **HTTP 200** - Resource retrieved or updated successfully.
- **HTTP 201** - Resource created successfully. Look for `html_url` or `url` in the JSON response for the new resource link.
- The `build-testcase` scripts pipe output through `jq -r` to print just the relevant field (e.g. repo name, PR URL).

### Failure patterns

| Status | Meaning | Common cause |
|--------|---------|--------------|
| 401 | Unauthorized | Token is expired, invalid, or missing |
| 403 | Forbidden | Token lacks required scopes or permissions |
| 404 | Not Found | Org, repo, or resource does not exist (or token cannot see it) |
| 422 | Validation Failed | Payload is malformed, resource already exists, or a constraint is violated |

When a script fails, the JSON response body contains a `"message"` field and often an `"errors"` array with details.

### Example error response

```json
{
  "message": "Validation Failed",
  "errors": [
    {
      "resource": "Repository",
      "code": "custom",
      "field": "name",
      "message": "name already exists on this account"
    }
  ]
}
```

## Verifying Results

Use the corresponding list/get scripts to confirm resources were created:

```bash
./list-repo.sh                        # List repository details
./list-organization-members.sh        # List org members
./list-branches.sh                    # List branches
./list-pull-requests.sh               # List pull requests
./list-repository-issues.sh           # List issues
./list-repository-webhooks.sh         # List webhooks
./get-a-repo.sh                       # Get a single repo
./get-branch-protection.sh            # Get branch protection rules
```

## Debugging

### JSON payloads in tmp/

Scripts write their JSON request bodies to `tmp/` before sending them (e.g. `tmp/skeleton.json`, `tmp/create-pull-request.json`). Inspect these files to verify the payload sent to the API:

```bash
cat tmp/create-pull-request.json | jq .
```

### Curl flags

The variable `curl_custom_flags` from `.gh-api-examples.conf` is passed to every curl call. Set it to `-v` or `--trace-ascii -` for verbose HTTP debugging.

### Base64 encoding

**IMPORTANT:** Always use `python3 base64encode.py` for base64 encoding. Never use native `base64` CLI tools - they behave inconsistently across platforms.

```bash
python3 base64encode.py < input-file
```

## Script Anatomy

Every script follows the same pattern (see `skeleton.sh`):

1. Source config: `. .gh-api-examples.conf`
2. Build a JSON payload with `jq -n` and write it to `tmp/`
3. Call `curl` with bearer-token auth, API version header, and the JSON payload
4. Output goes to stdout for piping through `jq` or other tools
