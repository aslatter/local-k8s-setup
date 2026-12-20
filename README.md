
# Local Kubernetes Environment

## Overview

The `./setup.sh` script creates a `kind` cluster and configures it with:

- a gateway named `"default"` (using an Envoy gateway controller)
- a local in-cluster issuer named `cluster-issuer`
- A per-namespace configmap `cluster-issuer-bundle` for trusting the in-cluster issuer

The script `./cleanup.sh` deletes the cluster.

## Demo app

```
kubectl apply -f demo/app.yaml

ENVOY_SERVICE=$(kubectl get svc -n envoy-gateway-system --selector=gateway.envoyproxy.io/owning-gateway-namespace=default,gateway.envoyproxy.io/owning-gateway-name=default -o jsonpath='{.items[0].metadata.name}')

kubectl -n envoy-gateway-system port-forward service/${ENVOY_SERVICE} 8888:80 &

curl --verbose http://localhost:8888/demo/get
```

This demo-app configures TLS between the gateway and the service.
