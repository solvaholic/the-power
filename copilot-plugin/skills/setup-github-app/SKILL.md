---
name: setup-github-app
description: >
  Guide agents through registering, configuring, and installing a GitHub App
  for use with the-power API test environment framework, including private key
  generation, .gh-api-examples.conf setup, and token verification.
keywords:
  - GitHub App
  - app
  - authentication
  - JWT
  - token
  - installation
  - private key
  - app ID
  - client ID
---

# Setup a GitHub App for the-power

This skill walks through the full process of creating a GitHub App and
configuring the-power to authenticate with it. At the end you will have a
working `ghs_` installation token you can use with the-power scripts.

> **Note:** All scripts referenced here must be run from the root of a
> the-power clone (the directory containing `.gh-api-examples.conf`).

## Prerequisites

- A GitHub organization where you have admin access.
- A clone of the-power with `.gh-api-examples.conf` already created
  (see `docs/setup.md`).
- The Ruby JWT gem:

  ```bash
  sudo gem install jwt
  ```

## Step-by-step process

### 1. Register the app

In the GitHub UI navigate to:

**Organization > Settings > Developer settings > GitHub Apps > New GitHub App**

Fill in the basics:

| Field | Example value |
|---|---|
| App name | `test-app` (must be unique across GitHub) |
| Homepage URL | `https://example.com/homepage` |
| Webhook URL | `https://example.com/webhook` (or use a [smee.io](https://smee.io) channel for testing) |

### 2. Set permissions

Choose the permissions the app needs for the scripts you plan to run. You can
start with a minimal set and add more later - but see the reminder about
approving permission changes below.

### 3. Create the app

Click **Create GitHub App**. You will land on the app's settings page.

### 4. Generate a private key

On the app settings page, scroll down to the **Private keys** section and click
**Generate a private key**. A `.pem` file will download automatically. Keep it
safe - you will need the path to this file in step 6.

### 5. Install the app on your organization

In the left sidebar click **Install App**, then click **Install** next to your
organization. Choose which repositories the app can access (all or selected).

### 6. Configure the-power

Edit `.gh-api-examples.conf` in your clone of the-power:

```bash
vi .gh-api-examples.conf
```

Under the **GitHub Apps** section, set:

```bash
private_pem_file=/path/to/your-app.private-key.pem
default_app_id=<App ID from the app settings page>
client_id=<Client ID from the app settings page>
default_installation_id=<Installation ID - see "Where to find IDs" below>
```

Also confirm the `org` value under the **Organization** section matches the
organization where you installed the app.

### 7. Verify the setup

Run:

```bash
./tiny-dump-app-token.sh
```

You should see output like:

```
++++++++++++++++++++++ App Token ++++++++++++++++++++++

ghs_w0wTh1sReAlLyIsAToKeN0rSomETH1nGLoOKSgrEAt

+++++++++++++++++++++++++++++++++++++++++++++++++++++++
```

If you get a `ghs_` token, the app is working. You can use it as a
`GITHUB_TOKEN` value or paste it into a GraphiQL header.

## Where to find IDs

| ID | Where to find it |
|---|---|
| App ID | `https://github.com/organizations/<ORG>/settings/apps/<APP_NAME>` - listed near the top of the page |
| Client ID | Same page as App ID |
| Installation ID | `https://github.com/organizations/<ORG>/settings/installations/<ID>` - click **Install App** in the sidebar, then the gear icon next to your organization |

## Important: approving permission changes

When you update an app's permissions, you **must** explicitly approve the change
in the installation UI. Navigate to:

```
https://github.com/organizations/<ORG>/settings/installations/<ID>
```

Click **Review request** and then **Accept new permissions**. If you skip this
step the permission change will not take effect. The UI can be a little quirky
about this.

## Key scripts

| Script | Purpose |
|---|---|
| `tiny-get-jwt.py` | Generate a JWT from the private key (Python) |
| `tiny-get-jwt.rb` | Generate a JWT from the private key (Ruby) |
| `tiny-call-get-jwt.sh` | Shell wrapper that calls `tiny-get-jwt.rb` and prints the JWT |
| `tiny-call-get-installation-token.sh` | Exchange a JWT for an installation access token |
| `tiny-dump-app-token.sh` | End-to-end helper - generates JWT, gets installation token, prints it |

## See also

- [docs/setting-up-a-gh-app.md](../../../docs/setting-up-a-gh-app.md) -
  original setup guide
- [SO YOU WANT TO USE A GITHUB APP ON YOUR ORG](https://gist.github.com/sn2b/acd544bdbe6e4fdf0dc3418b5df188a9) -
  by @sn2b
- [GitHub App Installation Token and Authenticating as a GitHub App](https://github.com/orgs/community/discussions/48186) -
  by @loujr
