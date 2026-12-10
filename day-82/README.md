# Day 82: ConfigMaps & Secrets – Application Configuration

## Overview
Created a `ConfigMap` (`day82-app-config`) and an `Opaque` `Secret` (`day82-app-secret`), and verified injecting both into a Pod (`day82-config-pod`) via `envFrom` and read-only `volumeMounts` (`day-82/config-secret-demo.yaml`).

## Key Concepts Covered
- **ConfigMaps:** Decoupling non-sensitive environment variables and configuration files (`app.properties`) from container images.
- **Secrets:** Managing sensitive credentials (`DB_USER`, `DB_PASSWORD`, `API_TOKEN`) via `stringData` and consuming them safely as environment variables and mounted files.
- **Consumption Patterns:** Comparing `envFrom` (environment injection) vs `volumeMounts` (file-based injection).
