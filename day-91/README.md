# Day 91: Jobs & CronJobs

## Overview
Configured Kubernetes `batch/v1` workloads in `day91-batch` (`day-91/jobs-cronjobs-demo.yaml`) and verified completion and scheduled execution (`day-91/verify-batch.sh`):
- **Parallel Batch `Job` (`day91-parallel-batch-job`):** Executed `3` required completions with `parallelism: 2` and `restartPolicy: Never`.
- **Scheduled `CronJob` (`day91-cleanup-cronjob`):** Defined a `*/5 * * * *` schedule with `concurrencyPolicy: Forbid` and triggered an on-demand verification `Job` via `kubectl create job --from=cronjob/...`.
