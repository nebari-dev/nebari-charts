# nebari-charts

Helm charts that install Nebari on a Kubernetes cluster.

> [!WARNING]
> This is a proof of concept for [ADR-0024](https://github.com/nebari-dev/nebari-infrastructure-core/pull/805). The charts are not published or supported yet, and they will change.

## Charts

Nebari is split into three charts because some components need others to be running before they can be installed, and Helm cannot wait for that inside one release. They are installed in this order:

| Chart | Contains |
| --- | --- |
| `nebari-base` | cert-manager and Envoy Gateway, with the Gateway API |
| `nebari-controllers` | trust-manager, CloudNativePG and the nebari-operator |
| `nebari` | Keycloak and its database, the gateway, the certificate issuers, the trust bundle, the OpenTelemetry collector and the landing page |

The charts do not create namespaces. [`namespaces.yaml`](namespaces.yaml) has the ones they expect, and it has to be applied first.

## Install

You need a cluster with a default StorageClass, plus `kubectl`, [Helm](https://helm.sh) and [helmfile](https://helmfile.readthedocs.io).

Clone this repository and run:

```bash
helmfile sync --state-values-set domain=nebari.example.com
```

This applies `namespaces.yaml` and installs the three charts in order. A first install takes about seven minutes.

On a cluster with no load balancer, such as kind, add `--state-values-set hostPorts=true` to publish the gateway on node ports 30080 and 30443.

To install with Helm alone, apply `namespaces.yaml` and then install the charts in the same order, with the namespaces and values that [`helmfile.yaml.gotmpl`](helmfile.yaml.gotmpl) uses.

```bash
DOMAIN=nebari.example.com

kubectl apply -f namespaces.yaml

helm install nebari-base charts/nebari-base -n envoy-gateway-system --wait --dependency-update

helm install nebari-controllers charts/nebari-controllers -n nebari-operator-system --wait --dependency-update \
  --set nebari-operator.manager.envOverrides.KEYCLOAK_EXTERNAL_URL=https://keycloak.$DOMAIN

helm install nebari charts/nebari -n nebari-system --wait --timeout 15m --dependency-update \
  --set global.nebari.domain=$DOMAIN \
  --set nebari-landing.httpRoute.hostname=$DOMAIN \
  --set nebari-landing.frontend.keycloak.url=https://keycloak.$DOMAIN \
  --set nebari-landing.frontend.oauth2Proxy.oidcIssuerUrl=https://keycloak.$DOMAIN/realms/nebari \
  --set nebari-landing.webapi.keycloak.issuerUrl=https://keycloak.$DOMAIN
```

## Check that it works

```bash
kubectl wait nebariapp/nebari-landing -n nebari-system --for=condition=Ready --timeout=15m
```

The landing page is served at the domain you set, and Keycloak at `keycloak.<domain>`. The Keycloak admin password is in the `keycloak-admin-credentials` Secret in the `keycloak` namespace.
