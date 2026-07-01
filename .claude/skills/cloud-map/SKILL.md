---
name: cloud-map
description: Survey a cloud account and write a short, current map of the setup (services, how they connect) into the repo, so the agent and the team keep that context. Use when asked to map, document, or summarise the cloud setup/architecture, or to refresh what's running. Read-only.
---

# Map the cloud (keep architecture in context)

Read-only. The goal is a short, human-readable picture of what's actually running and how it fits
together, saved into the repo so nobody has to re-explain the architecture every time.

## Procedure
1. Confirm account/project (read-only). Read `docs/<cloud>/conventions.md` first.
2. Inventory the main pieces (read-only): compute/services (Cloud Run, ECS, functions), data
   (databases, buckets, queues), networking (load balancers, DNS), and how they reference each other.
3. Keep it high-level \u2014 names, purpose, and connections. Don't dump every attribute or any secrets.
4. Write/update `docs/<cloud>/architecture.md` with:
   - a short bullet list of services and what each does,
   - a simple "talks to" list (A \u2192 B) showing connections,
   - the date it was generated.
5. Note anything surprising (orphaned resources, public exposure) as a short "worth a look" list.

## Why this matters
Once this map is in the repo, the agent has your real setup in context for every later question \u2014
so its answers and suggestions fit your world instead of a generic example. Refresh it when the
architecture changes.

## Output
A concise `architecture.md` (services, connections, date) plus a one-line summary in chat. Read-only:
it documents, it does not change anything.
