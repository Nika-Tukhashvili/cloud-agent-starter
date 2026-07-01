# GCP conventions (team reference — the agent greps this)

These are *our* rules. The agent should treat them as ground truth and prefer them over guesses.
Keep this file short and high-value; it is read into context.

## Projects & regions
- Default region: **europe-west1** (Belgium). Confirm before acting elsewhere.
- Sandbox/demo work happens in the **sandbox project** only. Never touch prod from this repo.
- We run Claude Code itself on **Vertex AI** in this org — billing flows through GCP.

## Naming
- Services: `msci-<team>-<service>-<env>` (e.g. `msci-data-feedback-sandbox`).
- Service accounts: `msci-<service>-<purpose>-sa@PROJECT.iam.gserviceaccount.com`.

## Labels (required on everything we create)
- `owner`, `env` (`sandbox`/`dev`/`prod`), `purpose`. Untagged = audit finding.

## IAM rules
- No `roles/owner` or `roles/editor` on workload service accounts — use predefined or custom roles.
- Never reuse the **default compute service account** for Cloud Run; create a least-privilege SA.
- Prefer Workload Identity over downloaded service-account keys. If a key exists, it's a finding.
- The agent's demo access should be a read-only role (`roles/viewer` or narrower).

## Cloud Run defaults
- Require authentication by default (`--no-allow-unauthenticated`).
- `min-instances=0` in sandbox so it scales to zero.
- Always set a dedicated runtime SA and the standard labels.
- **Health-check path: use `/health`, NOT `/healthz`.** Cloud Run runs on Knative, whose queue-proxy
  reserves the literal path `/healthz` for its own probing — requests to `/healthz` get a 404 at the
  edge and never reach the container. Every other path routes normally.

## Cloud Run source deploys (`--source`) — known pitfalls, read before deploying
These bit us on a fresh project. Handle them up front so a deploy doesn't fail mid-run:
1. **Build SA permission (one-time per project).** `gcloud run deploy --source` builds via Cloud Build,
   which uses the **default compute SA** (`<PROJECT_NUMBER>-compute@developer.gserviceaccount.com`) to
   read the uploaded source zip and push the image. On a fresh project it has no permissions. Grant it
   **`roles/cloudbuild.builds.builder`** once (project-scoped). This is a build-time binding, separate
   from the runtime SA (which stays at zero roles).
2. **IAM propagation lag — wait, don't stack roles.** After granting an IAM role, a retry within
   seconds can still 403 (e.g. "does not have storage.objects.get"). That is **propagation lag, not a
   missing permission** — `roles/cloudbuild.builds.builder` already includes `storage.objects.get`.
   **Wait ~60–90s, then retry the same command.** Do NOT pile on `roles/storage.objectViewer` etc.;
   you'll create redundant bindings that "fixed" it only because time passed.
3. **Verifying a private service.** Default services are `--no-allow-unauthenticated`, so a raw browser
   or curl hit returns **403 (expected, not a failure)**, and this org's policy blocks making them
   public (`allUsers` denied). Also `curl` is deny-listed in `.claude/settings.json`. To verify:
   - `gcloud run services describe SERVICE --region=... --format="value(status.conditions[0].status)"`
     → `True` means live (Cloud Run only routes traffic after its own health check passes).
   - Or `gcloud run services proxy SERVICE --region=... --port=8080` (authenticates as you), then
     browse `http://localhost:8080` and `/health`.

## Approval & cost rules
- IAM binding changes, deletes, public ingress: **human approval first**.
- Every sandbox project gets a budget + threshold alert on day one.
