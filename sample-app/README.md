# sample-app

A deliberately tiny HTTP service so the **deploy encore** in the demo has something real to ship.
No dependencies (Python standard library only), so the container build is fast and reliable in
front of an audience.

- `GET /`        → a hello message
- `GET /health`  → `ok` (the agent hits this after deploy to confirm the service is live)

> **Use `/health`, not `/healthz`, on Cloud Run.** Knative's queue-proxy (which Cloud Run runs on)
> reserves the literal path `/healthz` for its own probing, so requests to `/healthz` are answered at
> the edge (404) and never reach the container. `/healthz` still works locally.

## Run it locally (sanity check before the demo)
```bash
cd sample-app
python app.py            # serves on http://localhost:8080
curl localhost:8080/health   # -> ok
```

## How the agent uses it
The `gcp-deploy-cloud-run` skill builds this folder and deploys it to Cloud Run:
`min-instances=0` (scales to zero, costs nothing at idle), authentication required, a dedicated
runtime service account, and the standard `owner/env/purpose` labels. The agent prints the service
URL, curls `/health`, and reports the revision name so you can roll back with one command.

The same container deploys to **AWS ECS** for the AWS variant of the encore.

> Demo cleanup (after the talk):
> `gcloud run services delete msci-data-feedback-sandbox --region=europe-west1 --quiet`
