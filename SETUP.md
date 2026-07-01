# SETUP — connect the repo to real AWS & GCP and test it

Follow top to bottom. Copy-paste friendly. macOS assumed (you're on a Mac).

> First, a gotcha: `ls` hides dotfiles, so you didn't see them. The important files are there —
> run `ls -a` and you'll see `.mcp.json` and `.claude/`:
> ```bash
> ls -a          # shows .mcp.json, .claude, .gitignore, etc.
> cat .mcp.json  # the connections
> ```

---

## 1. Install the tools (once)

```bash
# Homebrew (skip if you have it): https://brew.sh
brew install node awscli google-cloud-sdk
curl -LsSf https://astral.sh/uv/install.sh | sh      # gives you uvx (for the AWS servers)
npm install -g @anthropic-ai/claude-code             # Claude Code, if not already installed

# sanity check
node -v && npx -v && uvx --version && aws --version && gcloud --version && claude --version
```

---

## 2. AWS — connect a read-only login (check mode)

You'll give the agent a **read-only** AWS login. Your own console login can still do more.

1. In the AWS console (ms-sandbox): **IAM → Users → Create user** → name `claude-readonly`.
2. Attach the managed policy **ReadOnlyAccess** → create the user.
3. Open the user → **Security credentials → Create access key → "Command Line Interface (CLI)"**.
   Copy the Access key ID and Secret.
4. Configure a named profile (your account is in **Stockholm = `eu-north-1`**):
   ```bash
   aws configure --profile sandbox-readonly
   #   AWS Access Key ID:     <paste>
   #   AWS Secret Access Key: <paste>
   #   Default region name:   eu-north-1
   #   Default output format: json
   ```
5. Test it:
   ```bash
   aws sts get-caller-identity --profile sandbox-readonly
   ```
   You should see your account ID and the `claude-readonly` user.

---

## 3. GCP — log in (build mode is fine here; it asks before changes)

```bash
gcloud auth login                         # opens a browser
gcloud auth application-default login     # opens a browser (needed by the MCP)
gcloud projects list                      # find your PROJECT_ID
gcloud config set project YOUR_PROJECT_ID
gcloud auth list                          # confirm the active account has a *
```

---

## 4. Point the repo at your accounts (edit `.mcp.json`)

Open `.mcp.json` and change three things:

- **aws-api** → set `"AWS_REGION": "eu-north-1"` (Stockholm), keep `"AWS_PROFILE": "sandbox-readonly"`.
- **gcp** → set `"CLOUDSDK_CORE_PROJECT": "YOUR_PROJECT_ID"`.
- Leave the rest as-is. `aws-docs`, `aws-pricing`, and `context7` need no credentials.

(The package names are already correct as of mid-2026: AWS servers run via `uvx awslabs.*`,
GCP via `npx -y @google-cloud/gcloud-mcp`, docs via `npx -y @upstash/context7-mcp`.)

---

## 5. Check everything, then start

```bash
bash scripts/verify-setup.sh     # should show OK for tools + AWS + GCP
claude                           # start Claude Code IN this folder
```

On first run Claude sees the project `.mcp.json` and **asks you to approve the servers** — say yes.
Then inside Claude:

```
/mcp        # lists the connected servers and their tools — confirm aws-* and gcp are green
```

If a server is red, the usual causes: not logged in (redo step 2/3), wrong project id, or a package
name changed (check the official AWS / Google MCP docs and update `.mcp.json`).

---

## 6. Try it (check mode first)

Read-only things that change nothing:

```
What AWS account and identity am I using right now? Confirm it's read-only.

Use the cost-check skill: what am I spending in GCP this month, what are the top items,
and what's the projected month-end total? Don't change anything.

Use the cloud-map skill to write a short map of my GCP project into docs/gcp/architecture.md.
```

## 7. Try a deploy (build mode)

```
Use the gcp-deploy-cloud-run skill to deploy ./sample-app to Cloud Run. Plan it first and show me
the command. Don't deploy until I approve.
```
It will show the command and **ask before deploying** — approve it. After it's live, ask it to roll
back or delete the service.

> Switching modes: it's the `/permissions` menu (or `Shift+Tab` to cycle) inside Claude, plus which
> login you point each connection at (read-only vs. change-capable). Start read-only; allow changes
> when you actually want to deploy.

---

## 8. Money hygiene
- AWS: set a budget alert (Billing → Budgets). You have $100 of credits — plenty for testing.
- GCP: see `STOP-GCP-CHARGES.md` if your free trial has ended and you're being billed.
