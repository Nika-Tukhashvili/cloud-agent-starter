---
name: gcp-deploy-cloud-run
description: Deploy a containerized service to Google Cloud Run following this team's conventions. Use when asked to deploy, ship, or release a service to GCP / Cloud Run. Plans first, deploys only after explicit human approval.
---

# Deploy to Cloud Run

Goal: get a container running on Cloud Run safely, with the team's naming, region, tagging, and
least-privilege service account. **Plan first; deploy only on explicit approval.**

## Procedure

1. **Confirm context.** Run `gcloud config list` (allow-listed) to confirm project + account.
   Default region is `europe-west1` unless told otherwise. Read `docs/gcp/conventions.md`.
1b. **Pre-flight for `--source` deploys (one-time per fresh project).** `--source` builds via Cloud
   Build using the **default compute SA** (`<PROJECT_NUMBER>-compute@developer.gserviceaccount.com`),
   which has no permissions on a fresh project and will 403 on the source zip. Before the first
   deploy, propose granting it **`roles/cloudbuild.builds.builder`** (project-scoped, ask-gated). Then
   **wait ~60–90s for IAM to propagate before deploying** — a 403 right after granting is propagation
   lag, not a missing role; do NOT stack extra roles (see Guardrails). This is a build-time binding,
   separate from the runtime SA, which stays at zero roles.
2. **Locate the artifact.** For the demo this is `./sample-app` (a tiny dependency-free container
   with a `/healthz` route). Build it from source or point at a prebuilt Artifact Registry image.
   Confirm it builds before proposing a deploy.
3. **Draft the deploy plan** (show this, don't run it yet):
   - Service name: `msci-<team>-<service>-<env>`.
   - Region, CPU/memory, min/max instances, concurrency.
   - **Dedicated runtime service account** with least privilege — NOT the default compute SA.
   - Ingress + auth setting (default: require auth unless the task says public).
   - Labels: `owner`, `env`, `purpose`.
4. **Get approval.** Present the exact `gcloud run deploy` command. Wait for the human to confirm.
5. **Deploy.** On approval, run the deploy (this is an `ask`-gated `gcloud` command). Then:
   - Print the service URL.
   - Report health. The service is private and `curl` is deny-listed, so do NOT try to curl the URL
     (it returns 403 — expected). Confirm liveness with
     `gcloud run services describe SERVICE --region=... --format="value(status.conditions[0].status)"`
     (`True` = live). If a live check is wanted, use `gcloud run services proxy SERVICE --region=...
     --port=8080` then hit `http://localhost:8080/health` (path is `/health`, never `/healthz`).
   - Show the revision name so it can be rolled back.

## Example deploy command (proposal form)

```bash
# Build straight from source (sample-app/) and deploy in one step:
gcloud run deploy msci-data-feedback-sandbox \
  --source=./sample-app \
  --region=europe-west1 \
  --service-account=msci-feedback-run-sa@PROJECT.iam.gserviceaccount.com \
  --no-allow-unauthenticated \
  --min-instances=0 --max-instances=3 --concurrency=80 \
  --memory=512Mi --cpu=1 \
  --labels=owner=YOU,env=sandbox,purpose=demo
```

## Guardrails

- Never deploy with `--allow-unauthenticated` unless the task explicitly requires a public endpoint
  (and note this org's policy blocks `allUsers`, so it will be rejected anyway).
- Never reuse the default compute service account **as the runtime SA**; create/point to a
  least-privilege runtime SA. (The compute SA is only the build-time identity — see step 1b.)
- **IAM propagation lag:** after granting any role, a retry within seconds may still 403. Wait
  ~60–90s and retry the *same* command. Never diagnose this as a missing permission and add more
  roles — `roles/cloudbuild.builds.builder` already includes `storage.objects.*`.
- **Health path is `/health`, never `/healthz`** — Knative's queue-proxy reserves `/healthz`, so it
  404s at the edge and never reaches the container.
- Rollback path: `gcloud run services update-traffic SERVICE --to-revisions=PREVIOUS=100`.
- For a demo, keep `min-instances=0` so it scales to zero and costs nothing at idle.

## Reference

Prefer the `gcp` MCP server / live `gcloud` for current flags and quotas rather than recalling them.
