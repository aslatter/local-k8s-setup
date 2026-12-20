
# Local Kubernetes Environment

The `./setup.sh` script creates a `kind` cluster and configures it with:

- a gateway named `"default"` (using an Envoy gateway controller)
- a local in-cluster issuer named `cluster-issuer`
- A per-namespace configmap `cluster-issuer-bundle` for trusting the in-cluster issuer

The script `./cleanup.sh` deletes the cluster.

