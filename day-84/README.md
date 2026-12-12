# Day 84: StatefulSets & Headless Services

## Overview
Deployed a `StatefulSet` (`web-stateful`) with two ordered replicas (`web-stateful-0` and `web-stateful-1`), backed by a `Headless` Service (`web-headless`, `clusterIP: None`) and per-replica `volumeClaimTemplates` (`data-web-stateful-0`, `data-web-stateful-1`). Verified individual pod DNS resolution and ordinal identity retention across pod deletion.

## Key Concepts Covered
- **StatefulSets:** Deterministic ordinal pod naming (`<name>-0`, `<name>-1`) and ordered lifecycle management.
- **Headless Services (`clusterIP: None`):** Direct pod-level DNS discovery (`<pod>.<service>.<ns>.svc.cluster.local`) without a single load-balanced virtual IP.
- **`volumeClaimTemplates`:** Dedicated persistent storage claims bound per stateful replica.
