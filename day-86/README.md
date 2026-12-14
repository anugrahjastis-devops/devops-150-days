# Day 86: Requests, Limits, QoS, LimitRanges & ResourceQuotas

## Overview
Configured namespace-level compute governance in `day86-resources` using a `LimitRange` (`day86-default-limits`) and `ResourceQuota` (`day86-ns-quota`), deployed Pods demonstrating `Guaranteed` and `Burstable` QoS classes alongside automatic `LimitRange` defaulting (`day-86/resources-governance.yaml`), and verified admission enforcement (`day-86/verify-resources.sh`).

## Key Concepts Covered
- **Requests & Limits:** Scheduling guarantees vs runtime CPU/memory ceilings.
- **QoS Classes:** Comparing `Guaranteed` (`requests == limits`) and `Burstable` behavior.
- **`LimitRange` & `ResourceQuota`:** Injecting container defaults and capping total namespace resource consumption.
