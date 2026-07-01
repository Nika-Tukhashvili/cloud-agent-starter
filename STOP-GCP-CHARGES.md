# STOP-GCP-CHARGES — your free trial ended and GCP is billing you

Goal: find what's costing money and turn it off. Two ways — do the quick manual pass first to stop
the bleeding, then optionally let the agent help.

## A. Find what's charging (2 minutes)
**Console:** Billing → **Reports**. Group by **Service** (and by **SKU**) for the current month.
The top one or two rows are almost always the culprit.

**Or CLI** — list the usual paid resources:
```bash
gcloud config set project YOUR_PROJECT_ID

gcloud compute instances list                 # running VMs (very common cost)
gcloud sql instances list                      # Cloud SQL databases (expensive, billed even idle)
gcloud container clusters list                 # GKE clusters
gcloud compute addresses list                  # reserved/static IPs (billed when not attached)
gcloud compute forwarding-rules list           # load balancers
gcloud compute disks list                       # persistent disks (billed even if unattached)
gcloud run services list                        # Cloud Run (costs only if min-instances > 0)
gcloud compute routers nats list --router-region=REGION 2>/dev/null  # Cloud NAT
```

## B. Turn it off (stop the bleeding)
Delete what you don't need. Common ones:
```bash
# VM: stop (keeps disk, small cost) or delete (removes it)
gcloud compute instances stop NAME --zone ZONE
gcloud compute instances delete NAME --zone ZONE

# Cloud SQL (usually the biggest surprise bill)
gcloud sql instances delete INSTANCE_NAME

# GKE cluster
gcloud container clusters delete CLUSTER_NAME --zone ZONE

# Release a reserved IP you're paying for
gcloud compute addresses delete NAME --region REGION

# Delete an unattached disk
gcloud compute disks delete NAME --zone ZONE

# Cloud Run service (or just set min-instances to 0 so it scales to zero)
gcloud run services delete SERVICE --region REGION
gcloud run services update SERVICE --region REGION --min-instances=0
```

> Tip: deleting the whole throwaway **project** is the cleanest way to stop every charge at once:
> Console → IAM & Admin → **Settings → Shut down**, or:
> ```bash
> gcloud projects delete YOUR_PROJECT_ID
> ```
> (30-day recovery window; nothing keeps billing after shutdown.)

## C. Stop it happening again
- Billing → **Budgets & alerts** → create a budget with a low cap and email alerts.
- For anything you keep: scale to zero where possible; no always-on VMs/SQL in a test project.

## D. Let the agent help (optional)
With the repo connected (see `SETUP.md`), in **check mode**:
```
Use the cost-check skill: read this month's GCP spend, list the top cost drivers with the resource
names, project the month-end total, and tell me exactly what to delete to stop the charges.
Don't change anything.
```
Then switch to **build mode** and have it delete them one at a time, approving each:
```
Delete the resources you listed, one at a time, asking me before each deletion.
```
This is a genuinely good real-world test of the repo — and it saves you money.
