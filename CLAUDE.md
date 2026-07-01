# CLAUDE.md — how to work in this repo

This repository connects you (the agent) to real cloud environments (AWS and GCP). Treat every
action as if it touches production, even when told the account is a sandbox.

## What this repo is for

Inspecting, reasoning about, and carefully operating on cloud infrastructure across AWS and GCP.
Common tasks: auditing IAM for least privilege, checking spend, deploying a service, and reading
logs to debug an incident.

## Operating rules (non-negotiable)

1. **Read before you write.** Default to inspection. Describe the current state and your proposed
   change *before* making any mutating call. Wait for explicit approval.
2. **Never read or print secrets.** Do not open `.env`, credentials files, service-account JSON,
   or anything under `secrets/`. If a task seems to need a secret, stop and ask.
3. **No destructive actions without a typed confirmation.** Deleting resources, detaching policies,
   modifying IAM bindings, force-pushing, or anything irreversible requires the human to confirm in
   plain words first.
4. **Prefer the cloud's own read APIs over shelling out.** Use the MCP tools. Only fall back to
   `aws`/`gcloud` CLI in Bash when a tool doesn't cover the need, and never pipe credentials.
5. **One change at a time.** Make a single logical change, show the result, then continue. Do not
   batch many infra mutations into one step.
6. **Cite the source of facts.** When you state a cloud limit, pricing number, or best practice,
   say whether it came from a docs MCP server, the live account, or `docs/` in this repo. If you're
   unsure, look it up rather than guessing — model training data lags real cloud services.

## How the pieces fit (so you use the right one)

- **MCP servers** (`.mcp.json`): your live, authenticated access to the accounts. Read-oriented.
- **Skills** (`.claude/skills/`): step-by-step procedures for how *this team* does specific jobs.
  Use the matching skill when its task comes up (least-privilege audit, Cloud Run deploy, cost check).
- **docs/** : this team's conventions and reference notes. Grep these first for naming, tagging,
  region, and approval rules before asking the human or hitting the network. For how the *cloud*
  works (service docs, SDK/Terraform APIs), don't recall from memory — query the doc MCP servers
  (`aws-docs`, `context7`). See `docs/README.md` for the hybrid model.
- **skills are extensible** : the starters are not a limit. Use whichever skill matches the
  task; the full list and how to add more are in `SKILLS.md`. Always prefer a specific skill over
  improvising.
- **sample-app/** : a tiny, dependency-free container used by the deploy demo. Build/deploy it with
  the `gcp-deploy-cloud-run` skill.
- **cloud-auditor sub-agent** (`.claude/agents/cloud-auditor.md`): dispatch read-only investigations
  here so the heavy log/IAM reading happens in its own context window and returns a summary.

## Conventions

- AWS region default: `eu-west-1`. GCP region default: `europe-west1`. Confirm before acting in
  another region.
- All created resources must be tagged/labelled `owner`, `env=sandbox`, and `purpose=demo`.
- Naming: `msci-<team>-<service>-<env>` (see `docs/aws/conventions.md` and `docs/gcp/conventions.md`).

## When in doubt

Stop and ask. A paused agent is cheap. A wrong `delete` is not.
