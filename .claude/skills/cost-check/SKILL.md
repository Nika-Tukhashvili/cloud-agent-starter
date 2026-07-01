---
name: cost-check
description: Estimate or report cloud spend across AWS and GCP. Use when asked what something costs, why a bill went up, where the money is going, or to set a budget. Read-only; proposes budgets/alerts but does not create them without approval.
---

# Cost check (AWS + GCP)

Goal: answer "what does this cost / where is the spend going" for either cloud, and recommend a
budget guardrail. Two modes: **estimate** (before building) and **report** (on existing spend).

## Estimate mode (pre-build)

1. List the resources in the proposed architecture (compute, storage, egress, managed services).
2. Use the **AWS Pricing MCP** (`aws-pricing`) for AWS unit prices; use the live GCP pricing /
   `gcloud` billing data for GCP. Do not recall prices from memory — they change.
3. Produce a monthly estimate with assumptions stated (region, usage, instance hours, egress GB).
   Give a low/expected/high range. Egress and idle-but-running instances are the usual surprises.

## Report mode (existing spend)

1. Pull cost data (AWS Cost Explorer via the API MCP; GCP billing export / `gcloud billing`).
2. Break down by service and by tag/label (`owner`, `env`, `purpose`). Flag anything untagged.
3. Identify the top 3 cost drivers and any month-over-month spikes. For a spike, name the resource.
4. **Month-end forecast:** take spend so far this month, work out the daily run-rate, and project
   the likely total by the end of the month. State the assumption (steady run-rate) and give a range.

## Optimise mode (make it cheaper)

After estimating or reporting, suggest concrete savings the human can review:
- right-size over-provisioned compute (CPU/memory bigger than usage),
- scale idle services to zero (e.g. Cloud Run `min-instances=0`),
- delete orphaned resources (unattached disks, idle load balancers),
- move infrequently-accessed storage to a cheaper class.
Present each as a suggestion with a rough monthly saving. Do NOT apply changes \u2014 propose only.

## Recommend a guardrail (always)

- Propose a **budget + alert** at a sensible threshold. Present the command; do not create it
  unless approved.
- AWS: a Budgets alert. GCP: a budget with threshold notifications.
- For sandbox/demo accounts, recommend a hard, low cap and scale-to-zero everywhere.

## Output

- **Mode** (estimate/report) and **scope** (account, region, period).
- **Breakdown table** (service → cost → % of total).
- **Top drivers** and any anomalies with the specific resource named.
- **Recommended budget/alert** (command form, for human approval).

## Why this matters (say it out loud)

Autonomous agents and idle infra are the two classic blowups. The unit price of tokens and compute
keeps falling, but consumption (loops, forgotten instances) is what wrecks budgets. A budget alert is
one command and prevents the "we forgot to set a limit" story.
