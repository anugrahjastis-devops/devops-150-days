# Day 83: PersistentVolumes, PVCs & StorageClasses

## Overview
Configured a custom `StorageClass` (`day83-retain-sc`) with `reclaimPolicy: Retain` and `volumeBindingMode: WaitForFirstConsumer`, bound a `PersistentVolumeClaim` (`day83-data-pvc`) to a provisioned `PersistentVolume`, and verified that data mounted at `/mnt/data` persists across Pod deletion and recreation (`day-83/storage-demo.yaml`).

## Key Concepts Covered
- **StorageClasses:** Defining provisioners, reclaim policies (`Retain` vs `Delete`), and `WaitForFirstConsumer` binding behavior.
- **PV & PVC Binding:** Decoupling storage capacity/access claims (`PersistentVolumeClaim`) from underlying volumes (`PersistentVolume`).
- **Lifecycle Persistence:** Confirming application data survives Pod replacement.
