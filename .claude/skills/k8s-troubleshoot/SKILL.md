---
name: k8s-troubleshoot
description: Diagnose Kubernetes pod and workload failures (CrashLoopBackOff, ImagePullBackOff, pending pods, failing deployments). Use when asked to debug a pod, troubleshoot a cluster, or investigate why a workload is unhealthy. Read-only diagnosis; never deletes or mutates resources.
---

# Kubernetes troubleshooting

Read-only. Diagnose and explain; recommend fixes for a human to apply. Never delete/scale/patch.

## Procedure
1. Scope it: namespace, workload name, symptom. Confirm cluster context (read-only).
2. Gather (read-only): `kubectl get pods -o wide`, `kubectl describe pod`, recent `kubectl logs`
   (and `--previous` for crashed containers), relevant events.
3. Map the symptom to likely cause:
   - CrashLoopBackOff - app error / bad config / failing liveness probe (read logs + probe config).
   - ImagePullBackOff - wrong image/tag or registry auth.
   - Pending - unschedulable: resource requests, node selectors/taints, PVC binding.
   - OOMKilled - memory limit too low.
4. Summarise root cause with evidence, and a recommended remediation for the human to apply.

## Output
Symptom - evidence (events/log lines, no secrets) - root cause - recommended fix (human-applied).
