# The skills & sub-agents in this repo (and how to add more)

You are **not limited to a fixed set** — skills cost zero context until triggered, so more
well-scoped skills is strictly better than fewer broad ones. Everything here is self-contained in
this repo: no external marketplaces, no third-party plugins to install or trust.

## Skills (`.claude/skills/<name>/SKILL.md`)

| Skill | What it does | Mutates? |
|-------|--------------|----------|
| `aws-least-privilege`   | Audit an AWS IAM role, propose a tighter policy | No (proposal only) |
| `gcp-iam-audit`         | Audit a GCP service account / bindings, propose least-privilege roles | No (proposal only) |
| `gcp-deploy-cloud-run`  | Deploy `sample-app/` to Cloud Run: plan → approve → deploy → roll back | Yes (approval-gated) |
| `cost-check`            | Estimate cost, forecast month-end, and suggest cheaper options | No |
| `cloud-map`             | Survey the account and write a short architecture map into the repo | No |
| `terraform-plan-review` | Review a `terraform plan`, flag destructive/risky changes | No |
| `k8s-troubleshoot`      | Diagnose pod/workload failures (CrashLoopBackOff, etc.) | No |
| `incident-logs-triage`  | Pull recent errors from CloudWatch / Cloud Logging, summarise cause | No |
| `secret-scan`           | Scan a diff/tree for leaked credentials before commit | No |

## Sub-agents (`.claude/agents/<name>.md`)
- `cloud-auditor` — read-only investigator with its own context window; returns a tight summary so
  heavy log/IAM reading doesn't clog the main session.

## Writing your own
Drop a folder under `.claude/skills/<name>/SKILL.md` with YAML frontmatter (`name`, `description`).
The `description` is the trigger — make it specific. Good next candidates: `aws-deploy-ecs` (mirror
of the Cloud Run skill), `dns-change-review`, `backup-verify`, `tls-cert-check`.

Add a sub-agent under `.claude/agents/` whenever a job needs an isolated context window
(e.g. a dedicated `deploy-agent` or `cost-agent`).

## Safety note for any skill
A skill is **instructions plus the commands it tells the agent to run**, executing with your
permissions. Keep `.claude/settings.json` deny/ask rules tight (no IAM mutation, no `.env` reads,
ask before any `aws`/`gcloud`), and review any skill you didn't write before letting it touch a real
account. Run new skills against the **sandbox** first.
