# Day 89: NetworkPolicies, CNI Concepts & Pod-to-Pod Traffic Isolation

## Overview
Created an isolated namespace (`day89-netpol`) with a `web-backend` Pod/Service (`8080`), an `allowed-client` Pod (`role=allowed-frontend`), and a `blocked-client` Pod (`role=untrusted-client`), defined `NetworkPolicy` rules (`default-deny-all`, `allow-frontend-to-backend-and-dns`, and `allow-clients-egress-to-backend-and-dns`) (`day-89/network-policy-demo.yaml`), and verified Pod-to-Pod connectivity behavior (`day-89/verify-netpol.sh`).

## Key Concepts Covered
- **CNI & Flat Pod Networking:** How CNI plugins assign Pod IPs and route traffic across cluster nodes.
- **Default-Deny `NetworkPolicy`:** Blocking unapproved Ingress/Egress traffic using `podSelector: {}`.
- **Label-Based Traffic Isolation:** Allowing `role=allowed-frontend` to reach `app=web-backend` on TCP `8080` while isolating `role=untrusted-client`.
