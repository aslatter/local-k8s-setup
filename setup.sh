#!/bin/bash

set -euo pipefail

ENVOY_GATEWAY_VERSION=v1.10.1
CERTMANAGER_VERSION=v1.22.0

# create cluster
kind create cluster

# create gateway class 'eg'
helm install eg oci://docker.io/envoyproxy/gateway-helm \
  --version $ENVOY_GATEWAY_VERSION \
  -n envoy-gateway-system \
  --create-namespace

kubectl wait --timeout=5m -n envoy-gateway-system \
  deployment/envoy-gateway --for=condition=Available

<<'EOF' cat | kubectl apply -f -
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: eg
spec:
  controllerName: gateway.envoyproxy.io/gatewayclass-controller
---
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: eg
spec:
  gatewayClassName: eg
  listeners:
    - name: http
      protocol: HTTP
      port: 80
EOF

# set up cert-manager and in-cluster issuer

helm install \
  cert-manager oci://quay.io/jetstack/charts/cert-manager \
  --version $CERTMANAGER_VERSION \
  --namespace cert-manager \
  --create-namespace \
  --set crds.enabled=true

<<'EOF' cat | kubectl apply -f -
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: selfsigned-issuer
spec:
  selfSigned: {}
---
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: selfsigned-ca
  namespace: cert-manager
spec:
  isCA: true
  commonName: selfsigned-ca
  secretName: root-secret
  privateKey:
    algorithm: ECDSA
    size: 384
  issuerRef:
    name: selfsigned-issuer
    kind: ClusterIssuer
    group: cert-manager.io
---
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: ca-issuer
spec:
  ca:
    # `ClusterIssuer` resource is not namespaced, so `secretName` is assumed to reference secret in `cert-manager` namespace.
    secretName: root-secret
EOF

# install and setup trust-manager

helm upgrade trust-manager oci://quay.io/jetstack/charts/trust-manager \
  --install \
  --version v0.26.0 \
  --namespace cert-manager \
  --set crds.enabled=true \
  --wait

<<'EOF' cat | kubectl apply -f -
apiVersion: trust.cert-manager.io/v1alpha1
kind: Bundle
metadata:
  name: ca-trust-bundle
spec:
  sources:
  - useDefaultCAs: false
  - secret:
      name: "root-secret"
      key: "tls.crt"
  target:
    configMap:
      key: "root-certs.pem"
EOF

