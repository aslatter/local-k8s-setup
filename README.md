
# Local Kubernetes Environment

The `./setup.sh` script creates a `kind` cluster and configures it with:

- a gateway named `"eg"` (using the Envoy gateway controller)
- a local in-cluster issuer named `ca-issuer`
- A per-namespace configmap `cluster-ca-bundle` for trusting the in-cluster issuer

The script `./cleanup.sh` deletes the cluster.

