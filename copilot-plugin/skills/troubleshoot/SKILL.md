---
name: troubleshoot
description: >
  Diagnose and fix common issues in the-power GitHub API test environment.
  Covers SSL/certificate errors, token and authentication problems,
  HTTP error codes, rate limits, GHES admin API issues, and configuration
  verification.
keywords:
  - troubleshoot
  - debug
  - error
  - fix
  - SSL
  - certificate
  - token
  - rate limit
  - 401
  - 403
  - 404
  - 422
  - known issues
---

# Troubleshoot

Use this skill to diagnose and resolve common issues when working with
the-power scripts and the GitHub API.

> **Note:** Diagnostic scripts must be run from the root of a the-power
> clone (the directory containing `.gh-api-examples.conf`). If you are in
> a Copilot worktree or another project, `cd` there first.

## Known Issues

### SSL certificate verification failures (macOS Python)

When running `configure.py`, Python may fail with:

```
SSL: CERTIFICATE_VERIFY_FAILED] certificate verify failed: unable to get local issuer certificate
```

**Fix:** Go to your Python.framework directory and run the
`Install Certificates.command` script. This installs the certifi
CA bundle so Python can verify SSL certificates on macOS.

### Self-signed certificates on GHES

If curl fails with "SSL certificate problem: self signed certificate"
when targeting a GitHub Enterprise Server instance:

**Fix:** Edit `.gh-api-examples.conf` and set:

```
curl_custom_flags="--insecure"
```

This tells curl to skip certificate verification. Only use this for
trusted internal GHES instances with self-signed certs.

### base64 encoding breaks scripts

**ALWAYS use `python3 base64encode.py` for base64 encoding.** Never use
native `base64` CLI tools. The Homebrew `base64` command on macOS
produces different output than expected and will break create-commit
scripts. See [#70](https://github.com/gm3dmo/the-power/issues/70) for
the backstory.

### Chrome storage issues with smee.io

If smee.io stops working or behaves oddly in Chrome, the browser's
storage for smee.io may be full.

**Fix:** Open Chrome > More Tools > Developer Tools > Application >
Storage. Clear (remove) the smee entries.

## HTTP Error Diagnosis

### 401 Unauthorized

The token is not being accepted. Common causes:

- **Bad token** - the token value is wrong or malformed
- **Expired token** - personal access tokens and installation tokens expire
- **Wrong hostname** - the token was created on a different GitHub instance
  than the one in your config

### 403 Forbidden

The token is valid but lacks permission. Common causes:

- **Insufficient token scope** - the token does not have the required
  scope (e.g., `admin:org`, `repo`, `delete_repo`)
- **SSO not authorized** - for SAML/SSO orgs, the token must be
  explicitly authorized for SSO access
- **IP restrictions** - the org or enterprise has IP allow list rules
  that block your current IP

### 404 Not Found

The resource was not found - or you lack permission to see it. Common causes:

- **Wrong org/repo name** - check for typos in the org or repo name
- **Resource does not exist** - the issue, PR, team, etc. has not been
  created yet
- **Insufficient permissions** - GitHub returns 404 instead of 403 for
  private resources when the token lacks access. If you are sure the
  resource exists, check your token scopes

### 422 Unprocessable Entity

The request body failed validation. Common causes:

- **Validation error** - a required field is missing or has an invalid value
- **Resource already exists** - you are trying to create something that
  already exists (e.g., a repo, label, or team with the same name)
- **Invalid field values** - enum values, formats, or references that
  the API does not recognize

## Diagnostic Scripts

Run these scripts to verify your environment is working:

| Script | Purpose |
|--------|---------|
| `./get-authenticated-user.sh` | **Start here.** Confirms the token is valid and shows the login |
| `./get-an-organization.sh` | Verify the target org exists and is accessible |
| `./get-rate-limit-status-for-the-authenticated-user.sh` | Check rate limits (may 404 on GHES if rate limiting is disabled) |

Start with `./get-authenticated-user.sh` to confirm the token is accepted
and see which user it belongs to. Then use `./get-an-organization.sh` to
verify the target org.

> **Note:** `check-a-token.sh` POSTs to the `/applications` endpoint and
> often returns 401 on GHES even with a valid token. Prefer
> `get-authenticated-user.sh` for token validation.

## GHES Admin API Issues

The GHES management and admin APIs have different auth requirements:

- **Site admin endpoints** (e.g., `/admin/`, user suspend/promote)
  require a token from a user with **site-admin** privileges
- **Management console API** uses a different authentication mechanism
  (management console password or SSH), not a personal access token
- If you get 404 or 403 on admin endpoints, confirm the token belongs
  to a site-admin user

## Config Verification

To inspect your current configuration, run:

```bash
cat .gh-api-examples.conf
```

Check for:

- **hostname** - should match the target GitHub instance
  (e.g., `api.github.com` or your GHES hostname)
- **token** - should be set (do not share or log the full value)
- **org** and **team_slug** - should match existing resources on the
  target instance
- **curl_custom_flags** - check if `--insecure` is set when needed
  for self-signed certs
