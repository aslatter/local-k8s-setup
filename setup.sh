#!/bin/bash

set -euo pipefail

ENVOY_GATEWAY_VERSION=v1.10.1
CERTMANAGER_VERSION=v1.22.0
TRUSTMANAGER_VERSION=v0.26.0

# create cluster
kind create cluster

# install helm-managed components
helm install \
  envoy-gateway oci://docker.io/envoyproxy/gateway-helm \
  --version $ENVOY_GATEWAY_VERSION \
  --namespace envoy-gateway-system \
  --create-namespace

helm install \
  cert-manager oci://quay.io/jetstack/charts/cert-manager \
  --version $CERTMANAGER_VERSION \
  --namespace cert-manager \
  --create-namespace \
  --set crds.enabled=true

helm install \
  trust-manager oci://quay.io/jetstack/charts/trust-manager \
  --version $TRUSTMANAGER_VERSION \
  --namespace cert-manager \
  --set crds.enabled=true \
  --wait

# install k8s components
kubectl apply -f k8s

