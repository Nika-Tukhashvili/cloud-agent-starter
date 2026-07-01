---
name: incident-logs-triage
description: Pull recent errors from CloudWatch (AWS) or Cloud Logging (GCP) and summarise likely causes during an incident. Use when asked to debug, triage, investigate an outage, or find what's erroring. Read-only.
---

# Incident log triage (AWS + GCP)

Read-only. Gather the minimum logs needed; never restart/modify resources.

## Procedure
1. Confirm scope: which service, which time window, which account/project.
2. Pull recent error-level entries (CloudWatch Logs Insights / Cloud Logging filters) via MCP.
3. Cluster by message signature; identify the first occurrence and any correlated deploy/change.
4. Summarise: top error signatures, suspected cause, blast radius, and a recommended next step
   (e.g. roll back revision X) — flagged as requiring human approval. Do NOT perform remediation.

## Output
Incident scope · top signatures with counts & first-seen · suspected cause · recommended action
(human-approved). Prefer reading logs over shelling out.
