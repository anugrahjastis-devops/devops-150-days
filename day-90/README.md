# Day 90: Node Affinity, Pod Affinity, Taints & Tolerations

## Overview
Configured advanced Pod scheduling rules in `day90-scheduling` (`day-90/scheduling-demo.yaml`) and verified scheduler placement decisions (`day-90/verify-scheduling.sh`):
- **Node Affinity (`requiredDuringSchedulingIgnoredDuringExecution`):** Targeted nodes labeled `workload-tier=compute`.
- **Pod Affinity (`topologyKey: kubernetes.io/hostname`):** Co-located `day90-colocated-web` onto the exact node running `day90-cache-anchor`.
- **Taints & Tolerations (`NoSchedule`):** Tainted the worker node with `dedicated=gpu-batch:NoSchedule` and confirmed `day90-tolerated-pod` scheduled while `day90-untolerated-pod` remained `Pending`.
