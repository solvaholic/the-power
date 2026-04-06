---
name: configure
description: >
  Configure the-power for a target GitHub instance. Run configure.py to
  generate .gh-api-examples.conf with hostname, token, org, repo, and other
  settings. Covers interactive and non-interactive setup, GHES vs dotcom
  (api.github.com) differences, curl flags for self-signed certs, GitHub App
  configuration, scaling defaults, and integration with ghe-boot and cs-boot
  test instances.
keywords:
  - configure
  - setup
  - config
  - .gh-api-examples.conf
  - hostname
  - token
  - GHES
  - dotcom
  - instance
  - configure.py
  - environment.json
  - ghe-boot
  - cs-boot
---

# Configure

Generate the `.gh-api-examples.conf` file that every script in the-power
sources for connection settings. The configuration script `configure.py`
collects your target hostname, personal access token, and org name, then
writes the conf file into the current directory.

## Working directory

All scripts **must** be run from the root of a the-power repository clone.
If you are inside a Copilot worktree or a different project checkout, you
are probably NOT in the right directory.

Find an existing clone:

```bash
find ~ -maxdepth 5 -name "configure.py" -path "*/the-power/*" -not -path "*/copilot-plugin/*" 2>/dev/null
```

Or clone fresh:

```bash
git clone https://github.com/gm3dmo/the-power.git
cd the-power
```

**Worktree warning:** Tools like github-app create worktrees under
`~/.copilot/copilot-worktrees/` or `~/.copilot/worktrees/`. These paths
look like project roots but may be detached from the main checkout. Always
verify you are in a directory that contains `configure.py`, `build-testcase`,
and the other shell scripts before running commands.

## Interactive mode

Run `configure.py` with no arguments to be prompted for each value:

```bash
python3 configure.py
```

You will be asked for:

1. **GitHub hostname** - the API hostname of your target instance
   (e.g. `myserver.example.com` for GHES, or `api.github.com` for dotcom)
2. **Personal Access Token** - a PAT with the scopes you need
3. **Organization name** - defaults to `acme`
4. **Webhook URL** - defaults to a smee.io channel

## Non-interactive mode

Pass values on the command line for automation or CI:

```bash
python3 configure.py \
  --hostname myserver.example.com \
  --token ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx \
  --webhook-url https://events.hookdeck.com/e/src_abc123
```

Common flags:

| Flag | Default | Purpose |
|------|---------|---------|
| `--hostname HOST` | (prompted) | API hostname of the target GitHub instance |
| `--token TOKEN` | (prompted) | Personal access token |
| `--org NAME` | `acme` | Organization name |
| `--repo NAME` | `testrepo` | Default repository name |
| `--repo-webhook-url URL` | `smee` | Webhook URL (`smee` auto-creates a smee.io channel) |
| `--primer SCRIPT` | `pwr-get-octocat.sh` | Script to run after configuration completes |
| `--team-name NAME` | `Justice League` | Default team name |
| `--curl_custom_flags FLAGS` | `--no-progress-meter --fail-with-body` | Custom curl flags (see self-signed certs below) |
| `--app-configure` | `no` | Set to `yes` to configure a GitHub App |
| `--number-of-repos N` | `3` | Default count for bulk-create scripts |
| `--number-of-orgs N` | `3` | Default count for bulk org creation |
| `--enterprise-name NAME` | (empty) | Enterprise slug for enterprise API calls |

Run `python3 configure.py --help` for the full list.

## The config file: .gh-api-examples.conf

Every script begins with:

```bash
.  ./.gh-api-examples.conf
```

This sources the config into the shell environment. Key variables:

### Connection settings

| Variable | Example | Description |
|----------|---------|-------------|
| `hostname` | `myserver.example.com` | API hostname of the target instance |
| `GITHUB_TOKEN` | `ghp_...` | Personal access token used for Bearer auth |
| `GITHUB_API_BASE_URL` | `https://myserver.example.com/api/v3` | Full base URL for REST API calls |
| `GITHUB_APIV4_BASE_URL` | `https://myserver.example.com/api/graphql` | Full base URL for GraphQL API calls |
| `github_api_version` | `2022-11-28` | API version header value |

### Organization, repo, and branch settings

| Variable | Default | Description |
|----------|---------|-------------|
| `org` / `owner` | `acme` | Target organization |
| `repo` | `testrepo` | Target repository name |
| `base_branch` | `main` | Default branch for branch protection and PRs |
| `branch_name` | `new_branch` | Branch name for branch-creation scripts |
| `default_repo_visibility` | `private` | Visibility for repos created by scripts |
| `team` / `team_slug` | `Justice League` / `justice-league` | Default team name and slug |

### Curl flags and self-signed certificates

| Variable | Default | Description |
|----------|---------|-------------|
| `curl_custom_flags` | `--no-progress-meter --fail-with-body` | Flags passed to every curl call |

For GHES instances with self-signed certificates, set:

```
curl_custom_flags="--insecure"
```

This tells curl to skip TLS certificate verification. Only use this for
trusted internal instances.

### GitHub App settings

These are only needed when using GitHub App authentication with the-power.
Pass `--app-configure yes` to `configure.py` to be prompted for them, or
set them via flags:

| Variable | Flag | Description |
|----------|------|-------------|
| `app_private_pem` | `--app-private-pem` | Path to the app private key PEM file |
| `app_id` | `--app-id` | The App ID (integer) |
| `app_client_id` | `--app-client-id` | The App Client ID (string, e.g. `Iv1.abc123`) |
| `app_installation_id` | `--app-installation-id` | The installation ID for the target org |
| `app_client_secret` | `--app-client-secret` | The App client secret |

Enterprise-level apps have a parallel set of variables prefixed with
`ent_app_` (e.g. `ent_app_id`, `ent_app_private_pem`).

### Scaling defaults

These control how many resources the bulk-creation scripts produce:

| Variable | Default | Description |
|----------|---------|-------------|
| `number_of_repos` | `3` | Repositories to create |
| `number_of_orgs` | `3` | Organizations to create |
| `number_of_teams` | `3` | Teams to create |
| `number_of_branches` | `10` | Branches to create |
| `number_of_users_to_create_on_ghes` | `4` | Users to create (GHES only) |

### GHES admin settings

Only relevant when targeting a GitHub Enterprise Server instance:

| Variable | Default | Description |
|----------|---------|-------------|
| `admin_user` | `ghe-admin` | GHES site-admin username |
| `admin_password` | (set at configure time) | GHES admin password |
| `mgmt_port` | `8443` | Management console port |
| `mgmt_password` | (set at configure time) | Management console password |

## GHES vs dotcom differences

`configure.py` adjusts paths automatically based on the hostname:

| Setting | GHES (`myserver.example.com`) | dotcom (`api.github.com`) |
|---------|-------------------------------|---------------------------|
| `path_prefix` | `/api/v3` | (empty) |
| `graphql_path_prefix` | `/api/graphql` | `/graphql` |
| `GITHUB_API_BASE_URL` | `https://HOST/api/v3` | `https://api.github.com` |
| `GITHUB_APIV4_BASE_URL` | `https://HOST/api/graphql` | `https://api.github.com/graphql` |

GHES instances also support:

- Site-admin API endpoints (`/admin/`, suspend/promote users)
- Management console API (port 8443, separate password)
- Pre-receive hooks
- User creation via the admin API
- The `--insecure` curl flag for self-signed certificates

## Validating the configuration

After running `configure.py`, verify the config works:

```bash
./get-authenticated-user.sh
```

A successful response returns JSON with the authenticated user's `login`,
confirming the hostname, token, and API URL are all correct.

Then verify the target org exists:

```bash
./get-an-organization.sh
```

If this returns 404, the org does not exist yet. On GHES you can create it:

```bash
curl -sk -X POST \
  -H "Authorization: token ${GITHUB_TOKEN}" \
  -H "Content-Type: application/json" \
  "${GITHUB_API_BASE_URL}/admin/organizations" \
  -d "{\"login\":\"${org}\",\"admin\":\"$(./get-authenticated-user.sh | jq -r .login)\"}"
```

Or use `build-all.sh` instead of `build-testcase` - it creates the org,
team, and users automatically.

Other useful validation scripts:

| Script | Purpose |
|--------|---------|
| `./get-authenticated-user.sh` | Confirm which user the token belongs to |
| `./get-an-organization.sh` | Verify the target org exists and is accessible |
| `./get-rate-limit-status-for-the-authenticated-user.sh` | Check rate limits (may 404 on GHES if rate limiting is disabled) |

## Integration with ghe-boot and cs-boot

When running on a GHES test instance provisioned by ghe-boot (or cs-boot
in Codespaces), `configure.py` automatically reads connection details from
an `environment.json` file.

The lookup order is:

1. `./environment.json` (current directory)
2. `~/environment.json` (home directory)

If found, `configure.py` extracts the `hostname` and `token` from this
file and uses them as defaults. You can still override these with
`--hostname` and `--token` flags.

This means on a ghe-boot instance you can often just run:

```bash
python3 configure.py
```

and accept all defaults - the hostname and token are picked up from
`environment.json` automatically.

## Primer scripts

The `--primer` flag runs a script after configuration completes. The
default primer is `pwr-get-octocat.sh`, which makes a simple API call to
confirm connectivity. You can point this at any script to chain
configuration with a follow-up task:

```bash
python3 configure.py \
  --hostname myserver.example.com \
  --token ghp_xxxx \
  --primer build-testcase
```

## Re-configuring

Run `configure.py` again at any time to regenerate `.gh-api-examples.conf`.
You can also edit the file directly with any text editor to tweak
individual values without re-running the full configuration.
